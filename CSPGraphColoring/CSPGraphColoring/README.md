
# CSP Graph Coloring Solver (Swift)

## Overview
This project implements a **Constraint Satisfaction Problem (CSP) solver** for **graph coloring** using:

- **Backtracking**
- **MRV (Minimum Remaining Values)**
- **LCV (Least Constraining Value)**
- **AC-3 (Arc Consistency)**

It reads a text file describing a graph and the number of colors, and outputs either a valid coloring assignment or `failure`.

---

## Input Format
- First line: `colors=<k>` (integer k ≥ 1)
- Remaining lines: edges `u,v` (integers, undirected)
- Ignore blank lines or lines starting with `#`

**Example (`csp_small.txt`):**
