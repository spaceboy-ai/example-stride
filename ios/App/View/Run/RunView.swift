import MapKit
import SwiftUI

/// Record a run: the route draws live on the map, with time, distance,
/// current pace and a split banner at every kilometre.
struct RunView: View {
  @EnvironmentObject private var runStore: RunStore
  @Environment(\.uiThemeTokens) private var theme
  let onSaved: () -> Void

  @State private var camera: MapCameraPosition = .userLocation(fallback: .automatic)

  var body: some View {
    ZStack(alignment: .top) {
      map
        .ignoresSafeArea(edges: .bottom)

      if let split = runStore.splitBanner {
        SplitBanner(split: split)
          .padding(.top, 12)
          .transition(.move(edge: .top).combined(with: .opacity))
      }

      VStack {
        Spacer()
        statsPanel
      }
    }
    .animation(.spring(response: 0.35, dampingFraction: 0.85), value: runStore.splitBanner)
    .onAppear { components.run.prepare() }
    .onChange(of: runStore.lastLocation?.latitude) { _, _ in
      // Keep the runner centred at street level while recording.
      guard runStore.phase == .running, let here = runStore.lastLocation else { return }
      withAnimation(.linear(duration: 1)) {
        camera = .camera(MapCamera(centerCoordinate: here, distance: 1400))
      }
    }
    .onChange(of: runStore.phase) { _, phase in
      if phase == .saved {
        onSaved()
      }
    }
  }

  private var map: some View {
    Map(position: $camera) {
      UserAnnotation()
      if runStore.points.count > 1 {
        MapPolyline(coordinates: runStore.points.map(\.coordinate))
          .stroke(StrideStyle.routeCasing, style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
        MapPolyline(coordinates: runStore.points.map(\.coordinate))
          .stroke(StrideStyle.route, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
      }
      if let first = runStore.points.first {
        Annotation("Start", coordinate: first.coordinate) {
          Circle().fill(.green).stroke(.white, lineWidth: 3).frame(width: 16, height: 16)
        }
      }
    }
    .mapStyle(.standard(pointsOfInterest: .excludingAll))
    .mapControls {
      MapUserLocationButton()
      MapCompass()
    }
  }

  private var statsPanel: some View {
    VStack(spacing: 16) {
      HStack(alignment: .firstTextBaseline) {
        Stat(value: RunFormat.duration(runStore.elapsedSeconds), label: "Time")
        Stat(value: RunFormat.km(runStore.distanceMeters), label: "km")
        Stat(value: RunFormat.pace(runStore.currentPaceSecondsPerKm), label: "Pace /km")
      }

      if !runStore.splits.isEmpty {
        ScrollView(.horizontal, showsIndicators: false) {
          HStack(spacing: 8) {
            ForEach(runStore.splits) { split in
              Text("km \(split.kilometre)  \(RunFormat.pace(split.seconds))")
                .font(.footnote.monospacedDigit().weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(StrideStyle.route.opacity(0.14)))
                .foregroundStyle(StrideStyle.route)
            }
          }
        }
      }

      actionButton

      if case let .failed(message) = runStore.phase {
        Text(message)
          .font(.footnote)
          .foregroundStyle(theme.colors.statusError)
          .multilineTextAlignment(.center)
      }
    }
    .padding(20)
    .background(
      RoundedRectangle(cornerRadius: 28, style: .continuous)
        .fill(.regularMaterial)
        .shadow(color: .black.opacity(0.18), radius: 18, y: 6)
    )
    .padding(.horizontal, 12)
    .padding(.bottom, 12)
  }

  @ViewBuilder
  private var actionButton: some View {
    switch runStore.phase {
    case .running:
      Button {
        Task { await components.run.finish() }
      } label: {
        Label("Finish", systemImage: "stop.fill")
          .font(.title3.weight(.bold))
          .frame(maxWidth: .infinity)
          .padding(.vertical, 16)
          .background(Capsule().fill(Color.black))
          .foregroundStyle(.white)
      }
      .accessibilityIdentifier("finishRun")
    case .saving:
      ProgressView("Saving your run…")
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    default:
      Button {
        components.run.start()
      } label: {
        Label("Start run", systemImage: "figure.run")
          .font(.title3.weight(.bold))
          .frame(maxWidth: .infinity)
          .padding(.vertical, 16)
          .background(Capsule().fill(StrideStyle.route))
          .foregroundStyle(.white)
      }
      .accessibilityIdentifier("startRun")
    }
  }
}

private struct Stat: View {
  let value: String
  let label: String

  var body: some View {
    VStack(spacing: 2) {
      Text(value)
        .font(.system(size: 34, weight: .bold, design: .rounded).monospacedDigit())
        .contentTransition(.numericText())
        .lineLimit(1)
        .minimumScaleFactor(0.6)
      Text(label.uppercased())
        .font(.caption2.weight(.semibold))
        .foregroundStyle(.secondary)
    }
    .frame(maxWidth: .infinity)
  }
}

private struct SplitBanner: View {
  let split: KmSplit

  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: "flag.checkered")
        .font(.title2.weight(.bold))
      VStack(alignment: .leading, spacing: 2) {
        Text("Kilometre \(split.kilometre)")
          .font(.headline)
        Text("\(RunFormat.pace(split.seconds)) /km")
          .font(.title3.monospacedDigit().weight(.bold))
      }
      Spacer()
    }
    .foregroundStyle(.white)
    .padding(.horizontal, 18)
    .padding(.vertical, 14)
    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(StrideStyle.route))
    .shadow(color: .black.opacity(0.2), radius: 12, y: 4)
    .padding(.horizontal, 16)
  }
}
