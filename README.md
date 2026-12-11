# SwanGraph

SwanGraph provides unweighted `Graph` and `WeightedGraph` types. Either can be directed or undirected. Use any `Hashable` type for a node.

[![Swift 6](https://img.shields.io/badge/Swift-6-F49124.svg)](https://www.swift.org/)
[![Swift Package Manager](https://img.shields.io/badge/Swift_Package_Manager-compatible-52B1F4.svg)](https://www.swift.org/documentation/package-manager/)
[![Platforms](https://img.shields.io/badge/platforms-macOS_%7C_iOS_%7C_tvOS_%7C_watchOS-52B1F4.svg)](#requirements)
![Repository Size](https://img.shields.io/github/repo-size/SwanSuite/SwanGraph?color=lightgray)
[![GitHub release](https://img.shields.io/github/v/release/SwanSuite/SwanGraph?color=52B1F4)](https://github.com/SwanSuite/SwanGraph/releases)

[![Русский](https://img.shields.io/badge/Language-%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9-52B1F4.svg)](README.ru.md)

## Requirements

Swift 6.0 or later.

| Platform | Minimum version |
| --- | ---: |
| iOS | 13 |
| macOS | 10.15 |
| tvOS | 13 |
| watchOS | 6 |

## Installation

Add the package in Xcode and link `SwanGraph`, or add it to your Swift package dependencies.

```swift
.package(url: "https://github.com/SwanSuite/SwanGraph", from: "1.0.0")
```

## Unweighted route

```swift
import SwanGraph

var routes = Graph<String>(direction: .directed)
routes.addEdge(from: "Oslo", to: "Stockholm")
routes.addEdge(from: "Stockholm", to: "Helsinki")
routes.addEdge(from: "Oslo", to: "Copenhagen")
routes.addEdge(from: "Copenhagen", to: "Stockholm")

let path = routes.shortestPath(from: "Oslo", to: "Helsinki")
// ["Oslo", "Stockholm", "Helsinki"]
```

Use `.undirected` for routes that work in either direction. Adding an edge creates its endpoints as needed. Use `addNode` to add an isolated node. A repeated edge is counted once, and removing a node removes all of its incident edges.

`shortestPath` uses breadth-first search and returns both endpoints. It returns `nil` for an unreachable or missing destination. When several paths have the same length, any shortest path may be returned.

## Traversal

Both graph types offer `breadthFirst(from:)` and `depthFirst(from:)`. Each returns the starting node followed by every reachable node once. Breadth-first traversal groups nodes by distance in edges. Depth-first traversal follows each branch before moving to the next. Both follow the graph's edge direction and use only its connections. A missing start returns an empty array.

## Shortest weighted route

`WeightedGraph` uses Dijkstra's algorithm to minimize the sum of edge weights. Weights are finite, nonnegative `Double` values. Updating an undirected edge changes the weight in both directions.

```swift
import SwanGraph

func fastestRoute() throws -> (nodes: [String], weight: Double)? {
    var routes = WeightedGraph<String>(direction: .undirected)
    try routes.updateEdge(from: "Oslo", to: "Helsinki", weight: 9)
    try routes.updateEdge(from: "Oslo", to: "Stockholm", weight: 4)
    try routes.updateEdge(from: "Stockholm", to: "Helsinki", weight: 3)
    return routes.shortestPath(from: "Oslo", to: "Helsinki")
}

// try fastestRoute() returns (["Oslo", "Stockholm", "Helsinki"], 7.0).
```

Graphs have value semantics. Keep a node's equality and hash stable while it belongs to a graph.
