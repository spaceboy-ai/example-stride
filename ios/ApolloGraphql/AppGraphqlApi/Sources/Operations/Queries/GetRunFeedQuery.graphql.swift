// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI

public class GetRunFeedQuery: GraphQLQuery {
  public static let operationName: String = "GetRunFeed"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"query GetRunFeed($input: RunFeedInput!) { runFeed(input: $input) { __typename nodes { __typename ...RunFields } pageInfo { __typename ...PageInfoFields } } }"#,
      fragments: [PageInfoFields.self, RunFields.self]
    ))

  public var input: RunFeedInput

  public init(input: RunFeedInput) {
    self.input = input
  }

  public var __variables: Variables? { ["input": input] }

  public struct Data: AppGraphqlApi.SelectionSet {
    public let __data: DataDict
    public init(_dataDict: DataDict) { __data = _dataDict }

    public static var __parentType: any ApolloAPI.ParentType { AppGraphqlApi.Objects.Query }
    public static var __selections: [ApolloAPI.Selection] { [
      .field("runFeed", RunFeed.self, arguments: ["input": .variable("input")]),
    ] }
    public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      GetRunFeedQuery.Data.self
    ] }

    /// The caller's runs and their friends' runs, newest first by default.
    public var runFeed: RunFeed { __data["runFeed"] }

    /// RunFeed
    ///
    /// Parent Type: `RunConnection`
    public struct RunFeed: AppGraphqlApi.SelectionSet {
      public let __data: DataDict
      public init(_dataDict: DataDict) { __data = _dataDict }

      public static var __parentType: any ApolloAPI.ParentType { AppGraphqlApi.Objects.RunConnection }
      public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .field("nodes", [Node?].self),
        .field("pageInfo", PageInfo.self),
      ] }
      public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        GetRunFeedQuery.Data.RunFeed.self
      ] }

      public var nodes: [Node?] { __data["nodes"] }
      public var pageInfo: PageInfo { __data["pageInfo"] }

      /// RunFeed.Node
      ///
      /// Parent Type: `Run`
      public struct Node: AppGraphqlApi.SelectionSet {
        public let __data: DataDict
        public init(_dataDict: DataDict) { __data = _dataDict }

        public static var __parentType: any ApolloAPI.ParentType { AppGraphqlApi.Objects.Run }
        public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .fragment(RunFields.self),
        ] }
        public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
          GetRunFeedQuery.Data.RunFeed.Node.self,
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

        public struct Fragments: FragmentContainer {
          public let __data: DataDict
          public init(_dataDict: DataDict) { __data = _dataDict }

          public var runFields: RunFields { _toFragment() }
        }

        public typealias Route = RunFields.Route

        public typealias Split = RunFields.Split
      }

      /// RunFeed.PageInfo
      ///
      /// Parent Type: `PageInfo`
      public struct PageInfo: AppGraphqlApi.SelectionSet {
        public let __data: DataDict
        public init(_dataDict: DataDict) { __data = _dataDict }

        public static var __parentType: any ApolloAPI.ParentType { AppGraphqlApi.Objects.PageInfo }
        public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .fragment(PageInfoFields.self),
        ] }
        public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
          GetRunFeedQuery.Data.RunFeed.PageInfo.self,
          PageInfoFields.self
        ] }

        public var hasNextPage: Bool { __data["hasNextPage"] }
        public var endCursor: String? { __data["endCursor"] }

        public struct Fragments: FragmentContainer {
          public let __data: DataDict
          public init(_dataDict: DataDict) { __data = _dataDict }

          public var pageInfoFields: PageInfoFields { _toFragment() }
        }
      }
    }
  }
}
