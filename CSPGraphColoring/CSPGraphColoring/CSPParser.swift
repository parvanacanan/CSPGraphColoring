//
//  CSPParser.swift
//  CSPGraphColoring
//
//  Created by parvana on 20.10.25.
//
import Foundation

struct Edge {
    let u: Int
    let v: Int
}

class CSPGraph {
    var vertices: Set<Int> = []
    var edges: [Edge] = []
    var kColors: Int = 0
}

class CSPParser {
    static func parseFile(_ path: String) -> CSPGraph? {
        let graph = CSPGraph()
        guard let content = try? String(contentsOfFile: path) else {
            print("❌ Could not read file.")
            return nil
        }

        for line in content.split(separator: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }

            if trimmed.starts(with: "colors=") {
                if let k = Int(trimmed.replacingOccurrences(of: "colors=", with: "")) {
                    graph.kColors = k
                }
            } else if trimmed.contains(",") {
                let parts = trimmed.split(separator: ",")
                if parts.count == 2,
                   let u = Int(parts[0]),
                   let v = Int(parts[1]) {
                    graph.vertices.insert(u)
                    graph.vertices.insert(v)
                    // Normalize: u < v
                    let edge = u < v ? Edge(u: u, v: v) : Edge(u: v, v: u)
                    if !graph.edges.contains(where: { $0.u == edge.u && $0.v == edge.v }) {
                        graph.edges.append(edge)
                    }
                }
            }
        }

        // Self-loop check
        if graph.edges.contains(where: { $0.u == $0.v }) {
            return nil // immediate failure
        }

        return graph
    }
}

