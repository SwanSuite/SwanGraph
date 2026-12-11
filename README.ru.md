# SwanGraph

[English](README.md)

SwanGraph предоставляет граф без весов `Graph` и взвешенный граф `WeightedGraph`. Оба могут быть ориентированными или неориентированными. Узлом может быть любое значение типа `Hashable`.

## Подключение

Добавьте пакет в Xcode и подключите `SwanGraph` либо добавьте зависимость в манифест Swift-пакета.

```swift
.package(url: "https://github.com/SwanSuite/SwanGraph", from: "1.0.0")
```

## Путь без весов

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

Для маршрутов в обе стороны используйте `.undirected`. При добавлении ребра граф создаёт отсутствующие узлы. Изолированный узел можно добавить через `addNode`. Повторное ребро учитывается один раз, а удаление узла удаляет все его рёбра.

`shortestPath` использует поиск в ширину и возвращает путь вместе с начальным и конечным узлами. Для недостижимого или отсутствующего конечного узла метод возвращает `nil`. Если кратчайших путей несколько, метод может вернуть любой из них.

## Обход графа

У обоих типов есть методы `breadthFirst(from:)` и `depthFirst(from:)`. Каждый возвращает начальный узел и все достижимые узлы по одному разу. Обход в ширину группирует узлы по числу рёбер от начала. Обход в глубину проходит ветвь до конца, прежде чем перейти к следующей. Оба обхода учитывают направление рёбер, а порядок определяется связями между узлами. Для отсутствующего начального узла возвращается пустой массив.

## Кратчайший путь с весами

`WeightedGraph` использует алгоритм Дейкстры для поиска пути с минимальной суммой весов рёбер. Веса задаются конечными неотрицательными значениями `Double`. При обновлении неориентированного ребра вес меняется в обе стороны.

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

Граф имеет семантику значения. Пока узел находится в графе, его хеш и условия равенства должны оставаться стабильными.

Требования — Swift 6, macOS 10.15+, iOS 13+, tvOS 13+ или watchOS 6+.
