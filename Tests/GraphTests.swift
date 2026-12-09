//
//  GraphTests.swift
//  SwanGraph
//
//  Copyright © 2026 SwanSuite. Licensed under the MIT License.
//

import SwanGraph
import Testing

struct GraphTests {
    @Test
    func directedEdgesCanBeFollowedOnlyFromSourceToDestination() {
        var graph = Graph<String>(direction: .directed)
        let addedNode = graph.addNode("isolated")
        let addedDuplicateNode = graph.addNode("isolated")
        #expect(addedNode)
        #expect(!addedDuplicateNode)
        let addedEdge = graph.addEdge(from: "a", to: "b")
        let addedDuplicateEdge = graph.addEdge(from: "a", to: "b")
        #expect(addedEdge)
        #expect(!addedDuplicateEdge)
        #expect(graph.nodeCount == 3)
        #expect(graph.edgeCount == 1)
        #expect(Set(graph.nodes) == ["a", "b", "isolated"])
        #expect(graph.neighbors(of: "a") == ["b"])
        #expect(graph.neighbors(of: "b").isEmpty)
        let removedReverseEdge = graph.removeEdge(from: "b", to: "a")
        let removedEdge = graph.removeEdge(from: "a", to: "b")
        #expect(!removedReverseEdge)
        #expect(removedEdge)
        #expect(graph.nodeCount == 3)
        #expect(graph.edgeCount == 0)
    }

    @Test
    func undirectedEdgesCanBeRemovedFromEitherEnd() {
        var graph = Graph<Int>(direction: .undirected)
        let addedEdge = graph.addEdge(from: 1, to: 2)
        let addedReverseEdge = graph.addEdge(from: 2, to: 1)
        #expect(addedEdge)
        #expect(!addedReverseEdge)
        #expect(graph.edgeCount == 1)
        #expect(graph.containsEdge(from: 2, to: 1))
        #expect(graph.shortestPath(from: 2, to: 1) == [2, 1])
        let removedEdge = graph.removeEdge(from: 2, to: 1)
        #expect(removedEdge)
        #expect(graph.neighbors(of: 1).isEmpty)
        #expect(graph.neighbors(of: 2).isEmpty)
        #expect(graph.edgeCount == 0)
    }

    @Test
    func removingANodeClearsIncomingOutgoingAndSelfEdges() {
        var graph = Graph<Int>(direction: .directed)
        graph.addEdge(from: 0, to: 1)
        graph.addEdge(from: 1, to: 0)
        graph.addEdge(from: 1, to: 1)
        graph.addEdge(from: 1, to: 2)
        graph.addEdge(from: 0, to: 2)

        let removedNode = graph.removeNode(1)
        let removedAgain = graph.removeNode(1)
        #expect(removedNode)
        #expect(!removedAgain)
        #expect(Set(graph.nodes) == [0, 2])
        #expect(graph.neighbors(of: 0) == [2])
        #expect(graph.edgeCount == 1)
    }

    @Test
    func removingAnUndirectedNodeCountsItsSelfLoopOnce() {
        var graph = Graph<Int>(direction: .undirected)
        graph.addEdge(from: 1, to: 1)
        graph.addEdge(from: 1, to: 2)
        graph.addEdge(from: 2, to: 3)

        #expect(graph.edgeCount == 3)
        let removedNode = graph.removeNode(1)
        #expect(removedNode)
        #expect(graph.neighbors(of: 2) == [3])
        #expect(graph.edgeCount == 1)
        let removedEdge = graph.removeEdge(from: 2, to: 3)
        #expect(removedEdge)
        #expect(graph.edgeCount == 0)
    }

    @Test
    func findsFewestEdgesEvenWhenTheGraphHasACycle() {
        var graph = Graph<Int>(direction: .directed)
        graph.addEdge(from: 0, to: 1)
        graph.addEdge(from: 1, to: 2)
        graph.addEdge(from: 2, to: 0)
        graph.addEdge(from: 2, to: 4)
        graph.addEdge(from: 0, to: 3)
        graph.addEdge(from: 3, to: 4)
        graph.addNode(5)

        #expect(graph.shortestPath(from: 0, to: 4) == [0, 3, 4])
        #expect(graph.shortestPath(from: 4, to: 0) == nil)
        #expect(graph.shortestPath(from: 0, to: 5) == nil)
        #expect(graph.shortestPath(from: 5, to: 5) == [5])
        #expect(graph.shortestPath(from: 9, to: 9) == nil)
    }

    @Test
    func traversalsVisitReachableNodesOnceInTheirRespectiveOrders() {
        var graph = Graph<Int>(direction: .directed)
        graph.addEdge(from: 0, to: 1)
        graph.addEdge(from: 0, to: 2)
        graph.addEdge(from: 1, to: 3)
        graph.addEdge(from: 2, to: 4)
        graph.addEdge(from: 3, to: 0)
        graph.addEdge(from: 5, to: 0)

        let breadthFirst = graph.breadthFirst(from: 0)
        #expect(breadthFirst.first == 0)
        #expect(Set(breadthFirst.dropFirst().prefix(2)) == [1, 2])
        #expect(Set(breadthFirst.dropFirst(3)) == [3, 4])
        #expect(breadthFirst.count == 5)

        let depthFirst = graph.depthFirst(from: 0)
        #expect(depthFirst == [0, 1, 3, 2, 4] || depthFirst == [0, 2, 4, 1, 3])
        #expect(graph.breadthFirst(from: 99).isEmpty)
        #expect(graph.depthFirst(from: 99).isEmpty)
    }

    @Test
    func mutatingACopyPreservesTheOriginal() {
        var original = Graph<Int>(direction: .undirected)
        original.addEdge(from: 1, to: 2)
        var copy = original
        copy.removeNode(2)

        #expect(original.containsEdge(from: 1, to: 2))
        #expect(original.edgeCount == 1)
        #expect(copy.nodeCount == 1)
        #expect(copy.edgeCount == 0)
    }
}
