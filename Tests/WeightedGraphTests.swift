//
//  WeightedGraphTests.swift
//  SwanGraph
//
//  Copyright © 2026 SwanSuite. Licensed under the MIT License.
//

import SwanGraph
import Testing

struct WeightedGraphTests {
    @Test
    func dijkstraPrefersLowerWeightOverFewerEdges() throws {
        var graph = WeightedGraph<String>(direction: .directed)
        try graph.updateEdge(from: "a", to: "d", weight: 20)
        try graph.updateEdge(from: "a", to: "b", weight: 10)
        try graph.updateEdge(from: "a", to: "c", weight: 2)
        try graph.updateEdge(from: "c", to: "b", weight: 0)
        try graph.updateEdge(from: "b", to: "c", weight: 0)
        try graph.updateEdge(from: "b", to: "d", weight: 3)

        let path = try #require(graph.shortestPath(from: "a", to: "d"))
        #expect(path.nodes == ["a", "c", "b", "d"])
        #expect(path.weight == 5)
        #expect(graph.shortestPath(from: "d", to: "a") == nil)
        #expect(graph.shortestPath(from: "d", to: "d")?.weight == 0)
        #expect(graph.shortestPath(from: "a", to: "missing") == nil)
    }

    @Test
    func replacingAnUndirectedWeightUpdatesBothDirections() throws {
        var graph = WeightedGraph<Int>(direction: .undirected)
        let inserted = try graph.updateEdge(from: 1, to: 2, weight: 7)
        let replaced = try graph.updateEdge(from: 2, to: 1, weight: 3)

        #expect(inserted == nil)
        #expect(replaced == 7)
        #expect(graph.edgeCount == 1)
        #expect(graph.neighbors(of: 1) == [2: 3])
        #expect(graph.weight(from: 2, to: 1) == 3)
        #expect(graph.shortestPath(from: 2, to: 1)?.weight == 3)

        graph.removeNode(1)
        #expect(graph.edgeCount == 0)
        #expect(graph.neighbors(of: 2).isEmpty)
    }

    @Test
    func traversalsFollowUndirectedEdgesRegardlessOfWeight() throws {
        var graph = WeightedGraph<Int>(direction: .undirected)
        try graph.updateEdge(from: 1, to: 2, weight: 20)
        try graph.updateEdge(from: 2, to: 3, weight: 0)
        graph.addNode(4)

        #expect(graph.breadthFirst(from: 3) == [3, 2, 1])
        #expect(graph.depthFirst(from: 3) == [3, 2, 1])
        #expect(graph.breadthFirst(from: 4) == [4])
        #expect(graph.depthFirst(from: 4) == [4])
    }

    @Test(arguments: [-1.0, Double.nan, Double.infinity])
    func invalidWeightLeavesNodesAndEdgesUnchanged(weight: Double) throws {
        var graph = WeightedGraph<Int>(direction: .directed)
        try graph.updateEdge(from: 1, to: 2, weight: 4)

        #expect(throws: WeightedGraph<Int>.WeightError.invalidWeight) {
            try graph.updateEdge(from: 1, to: 3, weight: weight)
        }
        #expect(throws: WeightedGraph<Int>.WeightError.invalidWeight) {
            try graph.updateEdge(from: 1, to: 2, weight: weight)
        }

        #expect(graph.weight(from: 1, to: 2) == 4)
        #expect(!graph.containsNode(3))
        #expect(graph.edgeCount == 1)
    }

    @Test
    func overflowingPathRemainsReachableAndLosesToAFinitePath() throws {
        var graph = WeightedGraph<Int>(direction: .directed)
        try graph.updateEdge(from: 0, to: 1, weight: .greatestFiniteMagnitude)
        try graph.updateEdge(from: 1, to: 2, weight: .greatestFiniteMagnitude)

        let overflowing = try #require(graph.shortestPath(from: 0, to: 2))
        #expect(overflowing.nodes == [0, 1, 2])
        #expect(overflowing.weight == .infinity)

        try graph.updateEdge(from: 0, to: 2, weight: .greatestFiniteMagnitude)
        let finite = try #require(graph.shortestPath(from: 0, to: 2))
        #expect(finite.nodes == [0, 2])
        #expect(finite.weight == .greatestFiniteMagnitude)
    }
}
