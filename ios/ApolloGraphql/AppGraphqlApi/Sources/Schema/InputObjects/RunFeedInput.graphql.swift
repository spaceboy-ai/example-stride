// @generated
// This file was automatically generated and should not be edited.

import ApolloAPI

public struct RunFeedInput: InputObject {
  public private(set) var __data: InputDict

  public init(_ data: InputDict) {
    __data = data
  }

  public init(
    connection: ConnectionInput
  ) {
    __data = InputDict([
      "connection": connection
    ])
  }

  public var connection: ConnectionInput {
    get { __data["connection"] }
    set { __data["connection"] = newValue }
  }
}
