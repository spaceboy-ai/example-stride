// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI

public struct RunFields: AppGraphqlApi.SelectionSet, Fragment {
  public static var fragmentDefinition: StaticString {
    #"fragment RunFields on Run { __typename id title startedAt durationSeconds distanceMeters paceSecondsPerKm runnerName isMine route { __typename latitude longitude secondsFromStart } splits { __typename kilometre seconds } }"#
  }

  public let __data: DataDict
  public init(_dataDict: DataDict) { __data = _dataDict }

  public static var __parentType: any ApolloAPI.ParentType { AppGraphqlApi.Objects.Run }
  public static var __selections: [ApolloAPI.Selection] { [
    .field("__typename", String.self),
    .field("id", AppGraphqlApi.Id.self),
    .field("title", String.self),
    .field("startedAt", AppGraphqlApi.Instant.self),
    .field("durationSeconds", Int.self),
    .field("distanceMeters", Double.self),
    .field("paceSecondsPerKm", Double?.self),
    .field("runnerName", String.self),
    .field("isMine", Bool.self),
    .field("route", [Route].self),
    .field("splits", [Split].self),
  ] }
  public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
    RunFields.self
  ] }

  public var id: AppGraphqlApi.Id { __data["id"] }
  public var title: String { __data["title"] }
  public var startedAt: AppGraphqlApi.Instant { __data["startedAt"] }
  public var durationSeconds: Int { __data["durationSeconds"] }
  public var distanceMeters: Double { __data["distanceMeters"] }
  /// Average pace in seconds per kilometre; null for a run under 10 metres.
  public var paceSecondsPerKm: Double? { __data["paceSecondsPerKm"] }
  /// The runner's display name (never their email address).
  public var runnerName: String { __data["runnerName"] }
  /// True when the signed-in caller recorded this run.
  public var isMine: Bool { __data["isMine"] }
  public var route: [Route] { __data["route"] }
  public var splits: [Split] { __data["splits"] }

  /// Route
  ///
  /// Parent Type: `RoutePoint`
  public struct Route: AppGraphqlApi.SelectionSet {
    public let __data: DataDict
    public init(_dataDict: DataDict) { __data = _dataDict }

    public static var __parentType: any ApolloAPI.ParentType { AppGraphqlApi.Objects.RoutePoint }
    public static var __selections: [ApolloAPI.Selection] { [
      .field("__typename", String.self),
      .field("latitude", Double.self),
      .field("longitude", Double.self),
      .field("secondsFromStart", Double.self),
    ] }
    public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      RunFields.Route.self
    ] }

    public var latitude: Double { __data["latitude"] }
    public var longitude: Double { __data["longitude"] }
    /// Seconds since the run started.
    public var secondsFromStart: Double { __data["secondsFromStart"] }
  }

  /// Split
  ///
  /// Parent Type: `RunSplit`
  public struct Split: AppGraphqlApi.SelectionSet {
    public let __data: DataDict
    public init(_dataDict: DataDict) { __data = _dataDict }

    public static var __parentType: any ApolloAPI.ParentType { AppGraphqlApi.Objects.RunSplit }
    public static var __selections: [ApolloAPI.Selection] { [
      .field("__typename", String.self),
      .field("kilometre", Int.self),
      .field("seconds", Double.self),
    ] }
    public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      RunFields.Split.self
    ] }

    public var kilometre: Int { __data["kilometre"] }
    public var seconds: Double { __data["seconds"] }
  }
}
