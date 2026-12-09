//
//  WeightedGraph.swift
//  SwanGraph
//
//  Copyright © 2026 SwanSuite. Licensed under the MIT License.
//

/// A graph with one finite, nonnegative weight per edge.
/// Edges may connect a node to itself. Node and neighbor ordering is unspecified.
public struct WeightedGraph<Node: Hashable> {
    public typealias Direction = GraphDirection

    public enum WeightError: Error, Equatable, Sendable {
        case invalidWeight
    }

    /// The direction used by every edge.
    public var direction: Direction { storage.direction }

    /// The number of nodes, including isolated nodes.
    public var nodeCount: Int { storage.nodeCount }

    /// The number of edges. Undirected edges and self-loops each count once.
    public var edgeCount: Int { storage.edgeCount }

    /// A snapshot of the nodes in unspecified order. Takes O(V) time.
    public var nodes: [Node] { storage.nodes }

    private var storage: GraphStorage<Node, Double>

    /// Creates an empty graph in the given direction.
    public init(direction: Direction) {
        storage = GraphStorage(direction: direction)
    }

    /// Returns whether the node belongs to the graph.
    public func containsNode(_ node: Node) -> Bool {
        storage.containsNode(node)
    }

    /// Returns the weight of the edge, or nil if it does not exist.
    public func weight(from source: Node, to destination: Node) -> Double? {
        storage.edge(from: source, to: destination)
    }

    /// Returns the outgoing neighbors and their edge weights.
    public func neighbors(of node: Node) -> [Node: Double] {
        storage.edges(from: node)
    }

    /// Adds an isolated node and returns whether it was new.
    @discardableResult
    public mutating func addNode(_ node: Node) -> Bool {
        storage.addNode(node)
    }

    /// Sets an edge's weight and creates its endpoints if needed.
    /// Returns the previous weight, or nil for a new edge. Invalid weights leave the graph unchanged.
    @discardableResult
    public mutating func updateEdge(from source: Node, to destination: Node, weight: Double) throws -> Double? {
        guard weight.isFinite, weight >= 0 else { throw WeightError.invalidWeight }
        return storage.updateEdge(from: source, to: destination, value: weight)
    }

    /// Removes an edge while keeping its endpoints. Returns true if the edge existed.
    @discardableResult
    public mutating func removeEdge(from source: Node, to destination: Node) -> Bool {
        storage.removeEdge(from: source, to: destination)
    }

    /// Removes a node and all incident edges. Returns true if the node existed.
    /// Takes O(V) expected time for a directed graph, or O(degree) for an undirected graph.
    @discardableResult
    public mutating func removeNode(_ node: Node) -> Bool {
        storage.removeNode(node)
    }

    /// Visits the start and reachable nodes once, in increasing distance by edge count.
    /// Returns an empty array for a missing start. Ties have unspecified order.
    /// Takes O(V + E) expected time and O(V) space.
    public func breadthFirst(from source: Node) -> [Node] {
        storage.breadthFirst(from: source).nodes
    }

    /// Visits the start and reachable nodes once in depth-first discovery order.
    /// Returns an empty array for a missing start. Neighbor order is unspecified.
    /// Takes O(V + E) expected time and O(V) space.
    public func depthFirst(from source: Node) -> [Node] {
        storage.depthFirst(from: source)
    }

    /// Finds a minimum-weight path with Dijkstra's algorithm, including both endpoints.
    /// Returns nil for missing or unreachable nodes. Ties have unspecified order.
    /// The total weight is infinity if the accumulated weight exceeds Double's finite range.
    /// Takes O(V + E log(E + 1)) expected time and O(V + E) space.
    public func shortestPath(from source: Node, to destination: Node) -> (nodes: [Node], weight: Double)? {
        guard containsNode(source), containsNode(destination) else { return nil }

        var distances: [Node: Double] = [source: 0]
        var predecessors: [Node: Node] = [:]
        var frontier = DijkstraHeap<Node>()
        frontier.insert(node: source, distance: 0)

        while let (node, distance) = frontier.removeMinimum() {
            guard distances[node] == distance else { continue }
            if node == destination {
                return (reconstructPath(from: source, to: destination, predecessors: predecessors), distance)
            }
            for (neighbor, weight) in storage.edges(from: node) {
                let candidate = distance + weight
                if let previous = distances[neighbor], previous <= candidate { continue }
                distances[neighbor] = candidate
                predecessors[neighbor] = node
                frontier.insert(node: neighbor, distance: candidate)
            }
        }
        return nil
    }
}

extension WeightedGraph: Sendable where Node: Sendable {}

private struct DijkstraHeap<Node> {
    private var entries: [(node: Node, distance: Double)] = []

    mutating func insert(node: Node, distance: Double) {
        entries.append((node, distance))
        var child = entries.count - 1
        while child > 0 {
            let parent = (child - 1) / 2
            guard entries[child].distance < entries[parent].distance else { break }
            entries.swapAt(child, parent)
            child = parent
        }
    }

    mutating func removeMinimum() -> (node: Node, distance: Double)? {
        guard let minimum = entries.first else { return nil }
        let last = entries.removeLast()
        guard !entries.isEmpty else { return minimum }

        entries[0] = last
        var parent = 0
        while parent < entries.count / 2 {
            let left = parent * 2 + 1
            let right = left + 1
            let child = right < entries.count && entries[right].distance < entries[left].distance ? right : left
            guard entries[child].distance < entries[parent].distance else { break }
            entries.swapAt(parent, child)
            parent = child
        }
        return minimum
    }
}
