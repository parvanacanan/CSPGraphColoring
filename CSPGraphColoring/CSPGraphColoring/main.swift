//
//  main.swift
//  CSPGraphColoring
//
//  Created by parvana on 20.10.25.
//
import Foundation

// MARK: - CSP Solver
class CSPSolver {
    let graph: CSPGraph
    var domains: [Int: Set<Int>] = [:]
    var assignment: [Int: Int] = [:]
    var trail: [(Int, Int)] = []

    init(graph: CSPGraph) {
        self.graph = graph
        for v in graph.vertices {
            domains[v] = Set(1...graph.kColors)
        }
    }

    func neighbors(of varId: Int) -> [Int] {
        return graph.edges.compactMap { e in
            if e.u == varId { return e.v }
            if e.v == varId { return e.u }
            return nil
        }
    }

    // AC-3
    func ac3() -> Bool {
        var queue: [(Int, Int)] = []
        for edge in graph.edges {
            queue.append((edge.u, edge.v))
            queue.append((edge.v, edge.u))
        }

        while !queue.isEmpty {
            let (xi, xj) = queue.removeFirst()
            if revise(xi: xi, xj: xj) {
                if domains[xi]!.isEmpty { return false }
                for xk in neighbors(of: xi) where xk != xj {
                    queue.append((xk, xi))
                }
            }
        }
        return true
    }

    func revise(xi: Int, xj: Int) -> Bool {
        var revised = false
        for val in domains[xi]! {
            if !domains[xj]!.contains(where: { $0 != val }) {
                domains[xi]!.remove(val)
                trail.append((xi, val))
                revised = true
            }
        }
        return revised
    }

    // MRV: variable with smallest domain
    func selectUnassignedVariable() -> Int? {
        return graph.vertices
            .filter { assignment[$0] == nil }
            .min { (domains[$0]!.count < domains[$1]!.count) }
    }

    // LCV: least constraining values
    func orderDomainValues(for varId: Int) -> [Int] {
        let neighborVars = neighbors(of: varId).filter { assignment[$0] == nil }
        return domains[varId]!.sorted { val1, val2 in
            let count1 = neighborVars.reduce(0) { $0 + (domains[$1]?.contains(val1) ?? false ? 1 : 0) }
            let count2 = neighborVars.reduce(0) { $0 + (domains[$1]?.contains(val2) ?? false ? 1 : 0) }
            return count1 < count2
        }
    }

    func backtrack() -> Bool {
        if assignment.count == graph.vertices.count {
            return true
        }

        guard let varId = selectUnassignedVariable() else { return false }

        for val in orderDomainValues(for: varId) {
            assignment[varId] = val
            let savedTrail = trail
            if ac3() {
                if backtrack() { return true }
            }
            assignment[varId] = nil
            // undo domain changes
            for (v, removedVal) in trail.reversed() {
                domains[v]!.insert(removedVal)
            }
            trail = savedTrail
        }
        return false
    }

    func solve() -> Bool {
        return backtrack()
    }
}

// MARK: - Run CSP Solver
if let graph = CSPParser.parseFile("csp_small.txt") {
    let solver = CSPSolver(graph: graph)
    if solver.solve() {
        print("SOLUTION: \(solver.assignment)")
    } else {
        print("failure")
    }
} else {
    print("failure")
}
