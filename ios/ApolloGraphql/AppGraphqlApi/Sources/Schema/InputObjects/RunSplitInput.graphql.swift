// @generated
// This file was automatically generated and should not be edited.

import ApolloAPI

public struct RunSplitInput: InputObject {
  public private(set) var __data: InputDict

  public init(_ data: InputDict) {
    __data = data
  }

  public init(
    kilometre: Int,
    seconds: Double
  ) {
    __data = InputDict([
      "kilometre": kilometre,
      "seconds": seconds
    ])
  }

  public var kilometre: Int {
    get { __data["kilometre"] }
    set { __data["kilometre"] = newValue }
  }

  public var seconds: Double {
    get { __data["seconds"] }
    set { __data["seconds"] = newValue }
  }
}
