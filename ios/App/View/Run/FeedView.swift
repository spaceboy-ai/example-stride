import MapKit
import SwiftUI

/// The feed: the runner's runs and their friends' runs, newest first.
struct FeedView: View {
  @EnvironmentObject private var feedStore: FeedStore
  @Environment(\.uiThemeTokens) private var theme

  var body: some View {
    Group {
      if !feedStore.hasLoaded && feedStore.isLoading {
        ProgressView("Loading the feed…")
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      } else if let error = feedStore.errorMessage, feedStore.runs.isEmpty {
        ContentUnavailableView("The feed did not load", systemImage: "wifi.exclamationmark", description: Text(error))
      } else if feedStore.runs.isEmpty {
        ContentUnavailableView(
          "No runs yet",
          systemImage: "figure.run",
          description: Text("Record a run, or ask a friend to follow you back.")
        )
      } else {
        ScrollView {
          LazyVStack(spacing: 16) {
            ForEach(feedStore.runs, id: \.id) { run in
              RunCard(run: run, highlighted: run.id == feedStore.highlightedRunId)
            }
          }
          .padding(16)
        }
        .refreshable { await components.feed.reload() }
      }
    }
    .task { await components.feed.reload() }
  }
}

private struct RunCard: View {
  let run: RunData
  let highlighted: Bool
  @Environment(\.uiThemeTokens) private var theme

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      RouteMap(run: run)
        .frame(height: 190)
        .clipped()

      VStack(alignment: .leading, spacing: 12) {
        HStack(spacing: 10) {
          Text(String(run.runnerName.prefix(1)))
            .font(.headline.weight(.bold))
            .foregroundStyle(.white)
            .frame(width: 36, height: 36)
            .background(Circle().fill(run.isMine ? StrideStyle.route : Color.indigo))
          VStack(alignment: .leading, spacing: 1) {
            Text(run.isMine ? "You" : run.runnerName)
              .font(.subheadline.weight(.semibold))
            Text(Self.when(run.startedAt))
              .font(.caption)
              .foregroundStyle(.secondary)
          }
          Spacer()
          if highlighted {
            Text("Just now")
              .font(.caption.weight(.bold))
              .padding(.horizontal, 8)
              .padding(.vertical, 4)
              .background(Capsule().fill(StrideStyle.route))
              .foregroundStyle(.white)
          }
        }
        Text(run.title)
          .font(.title3.weight(.bold))
        HStack {
          CardStat(value: "\(RunFormat.km(run.distanceMeters)) km", label: "Distance")
          CardStat(value: RunFormat.duration(Double(run.durationSeconds)), label: "Time")
          CardStat(value: "\(RunFormat.pace(run.paceSecondsPerKm)) /km", label: "Pace")
        }
        if !run.splits.isEmpty {
          ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
              ForEach(run.splits, id: \.kilometre) { split in
                Text("km \(split.kilometre) \(RunFormat.pace(split.seconds))")
                  .font(.caption.monospacedDigit().weight(.semibold))
                  .padding(.horizontal, 8)
                  .padding(.vertical, 4)
                  .background(Capsule().fill(Color.secondary.opacity(0.12)))
              }
            }
          }
        }
      }
      .padding(14)
    }
    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(theme.colors.surface))
    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .stroke(highlighted ? StrideStyle.route : theme.colors.border, lineWidth: highlighted ? 2 : 1)
    )
  }

  static func when(_ iso: String) -> String {
    let parser = ISO8601DateFormatter()
    parser.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let date = parser.date(from: iso) ?? ISO8601DateFormatter().date(from: iso) ?? Date()
    return date.formatted(.relative(presentation: .named))
  }
}

private struct CardStat: View {
  let value: String
  let label: String

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(label.uppercased())
        .font(.caption2.weight(.semibold))
        .foregroundStyle(.secondary)
      Text(value)
        .font(.subheadline.monospacedDigit().weight(.bold))
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

/// A non-interactive map of one run's route.
private struct RouteMap: View {
  let run: RunData

  private var coordinates: [CLLocationCoordinate2D] {
    run.route.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
  }

  var body: some View {
    Map(initialPosition: .rect(Self.boundingRect(coordinates)), interactionModes: []) {
      MapPolyline(coordinates: coordinates)
        .stroke(StrideStyle.routeCasing, style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))
      MapPolyline(coordinates: coordinates)
        .stroke(StrideStyle.route, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
    }
    .mapStyle(.standard(pointsOfInterest: .excludingAll))
    .allowsHitTesting(false)
  }

  static func boundingRect(_ coordinates: [CLLocationCoordinate2D]) -> MKMapRect {
    let rect = coordinates.reduce(MKMapRect.null) { partial, coordinate in
      partial.union(MKMapRect(origin: MKMapPoint(coordinate), size: MKMapSize(width: 1, height: 1)))
    }
    guard !rect.isNull else { return MKMapRect.world }
    let pad = max(rect.size.width, rect.size.height) * 0.25 + 200
    return rect.insetBy(dx: -pad, dy: -pad * 1.3)
  }
}
