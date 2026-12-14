import CoreLocation
import Foundation

/// One recorded GPS fix on the current run.
struct TrackPoint: Equatable {
  let coordinate: CLLocationCoordinate2D
  let secondsFromStart: Double

  static func == (lhs: TrackPoint, rhs: TrackPoint) -> Bool {
    lhs.coordinate.latitude == rhs.coordinate.latitude
      && lhs.coordinate.longitude == rhs.coordinate.longitude
      && lhs.secondsFromStart == rhs.secondsFromStart
  }
}

/// One completed kilometre on the current run.
struct KmSplit: Equatable, Identifiable {
  let kilometre: Int
  let seconds: Double
  var id: Int { kilometre }
}

enum StrideTab: Equatable {
  case run
  case feed
}

enum RunPhase: Equatable {
  case idle
  case waitingForLocationPermission
  case running
  case saving
  case saved
  case failed(String)
}

/// The run being recorded (state only; RunComponent owns GPS and saving).
@MainActor
final class RunStore: ObservableObject {
  @Published var phase: RunPhase = .idle
  @Published var startedAt: Date?
  @Published var elapsedSeconds: Double = 0
  @Published var distanceMeters: Double = 0
  @Published var points: [TrackPoint] = []
  @Published var splits: [KmSplit] = []
  /// Rolling pace over the last stretch, seconds per kilometre.
  @Published var currentPaceSecondsPerKm: Double?
  /// The newest split, shown as a banner for a few seconds.
  @Published var splitBanner: KmSplit?
  @Published var lastLocation: CLLocationCoordinate2D?
  /// A tab a shortcut link asked the shell to show.
  @Published var requestedTab: StrideTab?

  var averagePaceSecondsPerKm: Double? {
    distanceMeters >= 10 ? elapsedSeconds / (distanceMeters / 1000) : nil
  }

  func reset() {
    phase = .idle
    startedAt = nil
    elapsedSeconds = 0
    distanceMeters = 0
    points = []
    splits = []
    currentPaceSecondsPerKm = nil
    splitBanner = nil
  }
}

/// The feed: the runner's runs and their friends' runs.
@MainActor
final class FeedStore: ObservableObject {
  @Published var runs: [RunData] = []
  @Published var isLoading = false
  @Published var errorMessage: String?
  @Published var hasLoaded = false
  /// The id of a run just saved from this phone, highlighted in the feed.
  @Published var highlightedRunId: String?
}
