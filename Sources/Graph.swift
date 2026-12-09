//
//  Graph.swift
//  SwanGraph
//
//  Copyright © 2026 SwanSuite. Licensed under the MIT License.
//

/// An unweighted graph with at most one edge between a pair of nodes in each direction.
/// Edges may connect a node to itself. Node and neighbor ordering is unspecified.
public struct Graph<Node: Hashable> {
    public typealias Direction = GraphDirection

    /// The direction used by every edge.
    public var direction: Direction { storage.direction }

    /// The number of nodes, including isolated nodes.
    public var nodeCount: Int { storage.nodeCount }

    /// The number of edges. Undirected edges and self-loops each count once.
    public var edgeCount: Int { storage.edgeCount }

    /// A snapshot of the nodes in unspecified order. Takes O(V) time.
    public var nodes: [Node] { storage.nodes }

    private var storage: GraphStorage<Node, Void>

    /// Creates an empty graph in the given direction.
    public init(direction: Direction) {
        storage = GraphStorage(direction: direction)
    }

    /// Returns whether the node belongs to the graph.
    public func containsNode(_ node: Node) -> Bool {
        storage.containsNode(node)
    }

    /// Returns whether the edge can be followed from the source to the destination.
    public func containsEdge(from source: Node, to destination: Node) -> Bool {
        storage.edge(from: source, to: destination) != nil
    }

    /// Returns the nodes reachable by following one edge from this node.
    /// A missing or isolated node has an empty neighbor set. Takes O(outdegree) expected time.
    public func neighbors(of node: Node) -> Set<Node> {
        Set(storage.edges(from: node).keys)
    }

    /// Adds an isolated node and returns whether it was new.
    @discardableResult
    public mutating func addNode(_ node: Node) -> Bool {
        storage.addNode(node)
    }

    /// Adds an edge and its endpoints if needed. Returns true if the edge was new.
    @discardableResult
    public mutating func addEdge(from source: Node, to destination: Node) -> Bool {
        storage.updateEdge(from: source, to: destination, value: ()) == nil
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

    /// Returns a path with the fewest edges, including both endpoints, or nil if no path exists.
    /// Ties have unspecified order. Takes O(V + E) expected time and O(V) space.
    public func shortestPath(from source: Node, to destination: Node) -> [Node]? {
        guard containsNode(source), containsNode(destination) else { return nil }

        let predecessors = storage.breadthFirst(from: source, until: destination).predecessors
        guard predecessors[destination] != nil else { return nil }
        return reconstructPath(from: source, to: destination, predecessors: predecessors)
    }
}

extension Graph: Sendable where Node: Sendable {}
