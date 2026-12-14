import AppGraphqlApi
import CoreLocation
import Foundation

/// Records a run: GPS through CoreLocation, distance, rolling pace, a split
/// at every kilometre, then saves it to the runner's account through the
/// typed GraphQL API.
@MainActor
final class RunComponent: NSObject, ObservableObject, CLLocationManagerDelegate {
  private let runStore: RunStore
  private let onSaved: () async -> Void
  private let manager = CLLocationManager()
  private var timer: Timer?
  private var lastLocation: CLLocation?
  private var lastSplitAtSeconds: Double = 0
  private var bannerTask: Task<Void, Never>?

  init(runStore: RunStore, onSaved: @escaping () async -> Void) {
    self.runStore = runStore
    self.onSaved = onSaved
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBest
    manager.activityType = .fitness
    manager.distanceFilter = kCLDistanceFilterNone
  }

  /// Show where the runner is before they start.
  func prepare() {
    if manager.authorizationStatus == .notDetermined {
      manager.requestWhenInUseAuthorization()
    }
    manager.startUpdatingLocation()
  }

  func start() {
    switch manager.authorizationStatus {
    case .denied, .restricted:
      runStore.phase = .failed("Location is off for Stride. Turn it on in Settings to record a run.")
      return
    case .notDetermined:
      runStore.phase = .waitingForLocationPermission
      manager.requestWhenInUseAuthorization()
      return
    default:
      break
    }
    runStore.reset()
    runStore.phase = .running
    runStore.startedAt = Date()
    lastLocation = nil
    lastSplitAtSeconds = 0
    Haptics.impact(.heavy)
    manager.startUpdatingLocation()
    timer?.invalidate()
    timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
      Task { @MainActor in self?.tick() }
    }
  }

  func finish() async {
    guard runStore.phase == .running, let startedAt = runStore.startedAt else { return }
    timer?.invalidate()
    timer = nil
    tick()
    runStore.phase = .saving
    Haptics.success()
    let route = runStore.points.map {
      RoutePointInput(
        latitude: $0.coordinate.latitude,
        longitude: $0.coordinate.longitude,
        secondsFromStart: $0.secondsFromStart
      )
    }
    let splits = runStore.splits.map { RunSplitInput(kilometre: $0.kilometre, seconds: $0.seconds) }
    let input = CreateRunInput(
      idempotencyKey: UUID().uuidString,
      fields: CreateRunFields(
        title: .none,
        startedAt: ISO8601DateFormatter().string(from: startedAt),
        durationSeconds: Int(runStore.elapsedSeconds.rounded()),
        distanceMeters: runStore.distanceMeters,
        route: route,
        splits: splits
      )
    )
    do {
      let saved = try await gql.createRun(input: input)
      store.feedStore.highlightedRunId = saved.id
      runStore.phase = .saved
      await onSaved()
    } catch {
      runStore.phase = .failed(error.localizedDescription)
    }
  }

  /// Handles Stride shortcut links; returns false for any other URL.
  func handleShortcutURL(_ url: URL) async -> Bool {
    switch (url.host, url.path) {
    case ("run", "/start"):
      runStore.requestedTab = .run
      if runStore.phase != .running { start() }
      return true
    case ("run", "/finish"):
      await finish()
      return true
    case ("feed", _):
      runStore.requestedTab = .feed
      await onSaved()
      return true
    default:
      return false
    }
  }

  func discard() {
    timer?.invalidate()
    timer = nil
    runStore.reset()
  }

  // MARK: - Clock and GPS

  private func tick() {
    guard runStore.phase == .running, let startedAt = runStore.startedAt else { return }
    runStore.elapsedSeconds = Date().timeIntervalSince(startedAt)
  }

  nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    Task { @MainActor in
      if self.runStore.phase == .waitingForLocationPermission,
         manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
        self.start()
      }
      if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
        manager.startUpdatingLocation()
      }
    }
  }

  nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    Task { @MainActor in
      for location in locations {
        self.record(location)
      }
    }
  }

  private func record(_ location: CLLocation) {
    runStore.lastLocation = location.coordinate
    guard runStore.phase == .running, let startedAt = runStore.startedAt else { return }
    guard location.horizontalAccuracy >= 0, location.horizontalAccuracy <= 50 else { return }
    let seconds = max(0, location.timestamp.timeIntervalSince(startedAt))
    if let previous = lastLocation {
      let step = location.distance(from: previous)
      // Ignore GPS jumps faster than a sprinter could move.
      let dt = max(location.timestamp.timeIntervalSince(previous.timestamp), 0.5)
      guard step / dt < 12 else { return }
      let before = runStore.distanceMeters
      runStore.distanceMeters += step
      recordSplitIfCrossed(before: before, after: runStore.distanceMeters, at: seconds, previousSeconds: runStore.points.last?.secondsFromStart ?? 0)
    }
    lastLocation = location
    runStore.points.append(TrackPoint(coordinate: location.coordinate, secondsFromStart: seconds))
    runStore.currentPaceSecondsPerKm = rollingPace()
  }

  private func recordSplitIfCrossed(before: Double, after: Double, at seconds: Double, previousSeconds: Double) {
    let nextKm = runStore.splits.count + 1
    let mark = Double(nextKm) * 1000
    guard before < mark, after >= mark else { return }
    // Interpolate the moment the kilometre mark was crossed.
    let fraction = (mark - before) / max(after - before, 0.001)
    let crossedAt = previousSeconds + (seconds - previousSeconds) * fraction
    let split = KmSplit(kilometre: nextKm, seconds: crossedAt - lastSplitAtSeconds)
    lastSplitAtSeconds = crossedAt
    runStore.splits.append(split)
    runStore.splitBanner = split
    Haptics.success()
    bannerTask?.cancel()
    bannerTask = Task { @MainActor in
      try? await Task.sleep(for: .seconds(6))
      if !Task.isCancelled, self.runStore.splitBanner == split { self.runStore.splitBanner = nil }
    }
  }

  /// Pace over roughly the last 30 seconds of movement.
  private func rollingPace() -> Double? {
    let points = runStore.points
    guard let last = points.last, points.count >= 3 else { return nil }
    var meters = 0.0
    var earliest = last
    for index in stride(from: points.count - 1, to: 0, by: -1) {
      let a = points[index], b = points[index - 1]
      meters += CLLocation(latitude: a.coordinate.latitude, longitude: a.coordinate.longitude)
        .distance(from: CLLocation(latitude: b.coordinate.latitude, longitude: b.coordinate.longitude))
      earliest = b
      if last.secondsFromStart - b.secondsFromStart >= 30 { break }
    }
    let seconds = last.secondsFromStart - earliest.secondsFromStart
    guard meters > 5, seconds > 0 else { return nil }
    return seconds / (meters / 1000)
  }
}

/// Loads the feed of the runner's and friends' runs.
@MainActor
final class FeedComponent: ObservableObject {
  private let feedStore: FeedStore

  init(feedStore: FeedStore) {
    self.feedStore = feedStore
  }

  func reload() async {
    feedStore.isLoading = true
    defer { feedStore.isLoading = false }
    do {
      let page = try await gql.fetchRunFeed(
        input: RunFeedInput(
          connection: ConnectionInput(
            pagination: PaginationInput(first: 30, after: .none),
            sort: [SortOrderInput(fieldName: "startedAt", direction: GraphQLEnum(.desc))]
          )
        )
      )
      feedStore.runs = page.nodes.compactMap { $0?.fragments.runFields }
      feedStore.errorMessage = nil
      feedStore.hasLoaded = true
    } catch {
      feedStore.errorMessage = error.localizedDescription
    }
  }
}

/// Formatting shared by the run and feed screens.
enum RunFormat {
  static func pace(_ secondsPerKm: Double?) -> String {
    guard let secondsPerKm, secondsPerKm.isFinite, secondsPerKm > 0, secondsPerKm < 3600 else { return "–:––" }
    let total = Int(secondsPerKm.rounded())
    return String(format: "%d:%02d", total / 60, total % 60)
  }

  static func duration(_ seconds: Double) -> String {
    let total = Int(seconds.rounded(.down))
    let h = total / 3600, m = (total % 3600) / 60, s = total % 60
    return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
  }

  static func km(_ meters: Double) -> String {
    String(format: "%.2f", meters / 1000)
  }
}
