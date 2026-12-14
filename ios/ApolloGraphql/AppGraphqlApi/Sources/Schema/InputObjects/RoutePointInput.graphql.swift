// @generated
// This file was automatically generated and should not be edited.

import ApolloAPI

public struct RoutePointInput: InputObject {
  public private(set) var __data: InputDict

  public init(_ data: InputDict) {
    __data = data
  }

  public init(
    latitude: Double,
    longitude: Double,
    secondsFromStart: Double
  ) {
    __data = InputDict([
      "latitude": latitude,
      "longitude": longitude,
      "secondsFromStart": secondsFromStart
    ])
  }

  public var latitude: Double {
    get { __data["latitude"] }
    set { __data["latitude"] = newValue }
  }

  public var longitude: Double {
    get { __data["longitude"] }
    set { __data["longitude"] = newValue }
  }

  public var secondsFromStart: Double {
    get { __data["secondsFromStart"] }
    set { __data["secondsFromStart"] = newValue }
  }
}
