// @generated
// This file was automatically generated and should not be edited.

import ApolloAPI

public struct CreateRunFields: InputObject {
  public private(set) var __data: InputDict

  public init(_ data: InputDict) {
    __data = data
  }

  public init(
    title: GraphQLNullable<String> = nil,
    startedAt: Instant,
    durationSeconds: Int,
    distanceMeters: Double,
    route: [RoutePointInput],
    splits: [RunSplitInput]
  ) {
    __data = InputDict([
      "title": title,
      "startedAt": startedAt,
      "durationSeconds": durationSeconds,
      "distanceMeters": distanceMeters,
      "route": route,
      "splits": splits
    ])
  }

  public var title: GraphQLNullable<String> {
    get { __data["title"] }
    set { __data["title"] = newValue }
  }

  public var startedAt: Instant {
    get { __data["startedAt"] }
    set { __data["startedAt"] = newValue }
  }

  public var durationSeconds: Int {
    get { __data["durationSeconds"] }
    set { __data["durationSeconds"] = newValue }
  }

  public var distanceMeters: Double {
    get { __data["distanceMeters"] }
    set { __data["distanceMeters"] = newValue }
  }

  public var route: [RoutePointInput] {
    get { __data["route"] }
    set { __data["route"] = newValue }
  }

  public var splits: [RunSplitInput] {
    get { __data["splits"] }
    set { __data["splits"] = newValue }
  }
}
