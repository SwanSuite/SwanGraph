//
//  GraphStorage.swift
//  SwanGraph
//
//  Copyright © 2026 SwanSuite. Licensed under the MIT License.
//

/// Whether an edge can be followed in one or both directions.
public enum GraphDirection: Sendable {
    case directed
    case undirected
}

struct GraphStorage<Node: Hashable, Edge> {
    let direction: GraphDirection
    private(set) var edgeCount = 0

    var nodeCount: Int { adjacency.count }
    var nodes: [Node] { Array(adjacency.keys) }

    private var adjacency: [Node: [Node: Edge]] = [:]

    init(direction: GraphDirection) {
        self.direction = direction
    }

    func containsNode(_ node: Node) -> Bool {
        adjacency[node] != nil
    }

    func edge(from source: Node, to destination: Node) -> Edge? {
        adjacency[source]?[destination]
    }

    func edges(from source: Node) -> [Node: Edge] {
        adjacency[source] ?? [:]
    }

    @discardableResult
    mutating func addNode(_ node: Node) -> Bool {
        guard adjacency[node] == nil else { return false }
        adjacency[node] = [:]
        return true
    }

    mutating func updateEdge(from source: Node, to destination: Node, value: Edge) -> Edge? {
        addNode(destination)
        let previous = adjacency[source, default: [:]].updateValue(value, forKey: destination)
        if direction == .undirected, source != destination {
            adjacency[destination, default: [:]].updateValue(value, forKey: source)
        }
        if previous == nil {
            edgeCount += 1
        }
        return previous
    }

    mutating func removeEdge(from source: Node, to destination: Node) -> Bool {
        guard adjacency[source]?.removeValue(forKey: destination) != nil else { return false }
        if direction == .undirected, source != destination {
            adjacency[destination]?.removeValue(forKey: source)
        }
        edgeCount -= 1
        return true
    }

    mutating func removeNode(_ node: Node) -> Bool {
        guard let outgoing = adjacency.removeValue(forKey: node) else { return false }
        edgeCount -= outgoing.count

        switch direction {
        case .directed:
            let sources = adjacency.compactMap { source, destinations in
                destinations[node] == nil ? nil : source
            }
            for source in sources {
                adjacency[source]?.removeValue(forKey: node)
            }
            edgeCount -= sources.count
        case .undirected:
            for neighbor in outgoing.keys where neighbor != node {
                adjacency[neighbor]?.removeValue(forKey: node)
            }
        }
        return true
    }

    func breadthFirst(from source: Node, until destination: Node? = nil) -> (nodes: [Node], predecessors: [Node: Node]) {
        guard containsNode(source) else { return ([], [:]) }

        var predecessors = [source: source]
        var queue = [source]
        var offset = 0

        while offset < queue.count {
            let node = queue[offset]
            if let destination, node == destination { break }
            offset += 1
            for neighbor in edges(from: node).keys where predecessors[neighbor] == nil {
                predecessors[neighbor] = node
                queue.append(neighbor)
            }
        }
        return (queue, predecessors)
    }

    func depthFirst(from source: Node) -> [Node] {
        guard containsNode(source) else { return [] }

        var visited: Set<Node> = [source]
        var nodes = [source]
        var stack = [edges(from: source).keys.makeIterator()]
        while !stack.isEmpty {
            let current = stack.count - 1
            guard let neighbor = stack[current].next() else {
                stack.removeLast()
                continue
            }
            if visited.insert(neighbor).inserted {
                nodes.append(neighbor)
                stack.append(edges(from: neighbor).keys.makeIterator())
            }
        }
        return nodes
    }
}

extension GraphStorage: Sendable where Node: Sendable, Edge: Sendable {}

func reconstructPath<Node: Hashable>(
    from source: Node, to destination: Node, predecessors: [Node: Node]
) -> [Node] {
    var path = [destination]
    var node = destination
    while node != source, let predecessor = predecessors[node] {
        path.append(predecessor)
        node = predecessor
    }
    return path.reversed()
}
