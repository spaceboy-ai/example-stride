// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI

public class CreateRunMutation: GraphQLMutation {
  public static let operationName: String = "CreateRun"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"mutation CreateRun($input: CreateRunInput!) { createRun(input: $input) { __typename ...RunFields } }"#,
      fragments: [RunFields.self]
    ))

  public var input: CreateRunInput

  public init(input: CreateRunInput) {
    self.input = input
  }

  public var __variables: Variables? { ["input": input] }

  public struct Data: AppGraphqlApi.SelectionSet {
    public let __data: DataDict
    public init(_dataDict: DataDict) { __data = _dataDict }

    public static var __parentType: any ApolloAPI.ParentType { AppGraphqlApi.Objects.Mutation }
    public static var __selections: [ApolloAPI.Selection] { [
      .field("createRun", CreateRun.self, arguments: ["input": .variable("input")]),
    ] }
    public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
      CreateRunMutation.Data.self
    ] }

    public var createRun: CreateRun { __data["createRun"] }

    /// CreateRun
    ///
    /// Parent Type: `Run`
    public struct CreateRun: AppGraphqlApi.SelectionSet {
      public let __data: DataDict
      public init(_dataDict: DataDict) { __data = _dataDict }

      public static var __parentType: any ApolloAPI.ParentType { AppGraphqlApi.Objects.Run }
      public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .fragment(RunFields.self),
      ] }
      public static var __fulfilledFragments: [any ApolloAPI.SelectionSet.Type] { [
        CreateRunMutation.Data.CreateRun.self,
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
  }
}
