package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"

Point :: struct {
    x: int,
    y: int,
}

Grid :: struct {
    cells: [][]u8,
    robots: [dynamic]Point,
    shelters: [dynamic]Point,
}

print_g :: proc(G: [][]u8, i0: int = -1, j0: int = -1) {
    for i in 0..<len(G) {
        for j in 0..<len(G[i]) {
            // if i == i0 && j == j0 { fmt.print("\x1b[32m") }
            fmt.print(rune(G[i][j]))
            // fmt.print("\x1b[0m")
        }
        fmt.println()
    }
    fmt.println()
}

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println(err)
        panic("Error")
    }

    lines := strings.split_lines(string(data))
    grids := make([dynamic]Grid)
    next := 0
    for {
        h := 0
        for i in next..<len(lines) {
            if lines[i] == "" { break }
            h += 1
        }
        grid := Grid{}
        grid.cells = make([][]u8, h)
        grid.robots = make([dynamic]Point)
        for i in next..<(next+h) {
            line := lines[i]
            row := make([]u8, len(line))
            copy(row, transmute([]u8)line)
            grid.cells[i-next] = row

            for c, j in row {
                if c == '@' {
                    // Robot coordinates are relative to this grid, just like
                    // the rows stored in grid.cells.
                    append(&grid.robots, Point{i-next, j})
                }
            }
        }
        next = next + h + 1
        append(&grids, grid)
        if next == len(lines) { break }
    }

    if os.args[2] == "1" {
        result := 1
        for &grid, i in grids { result *= solve(&grid) }
        fmt.println(result)
    } else {
    }
}

Void :: struct {}

solve :: proc(G: ^Grid) -> int {
    result, seen := 0, make(map[Point]Void)
    for robot in G.robots {
        t := bfs(G, &seen, robot)
        result += t
        fmt.printf("\x1b[33m%v %v\x1b[0m\n", robot, t)
    }
    return result
}

Pair :: struct {
    p: Point,
    d: int,
}

bfs :: proc(G: ^Grid, seen: ^map[Point]Void, start: Point) -> int {
    worklist, workidx := make([dynamic]Pair), 0
    append(&worklist, Pair{start, 0})
    for workidx < len(worklist) {
        curr := worklist[workidx]
        seen[curr.p] = Void{}
        workidx += 1
        points := neighbors(G^, seen^, curr.p)
        for p in points {
            if G.cells[p.x][p.y] == 'S' { return curr.d + 1 }
            append(&worklist, Pair{p, curr.d+1})
        }
    }
    return 1000000000000000
}

neighbors :: proc(G: Grid, seen: map[Point]Void, p: Point) -> [dynamic]Point {
    points := make([dynamic]Point)
    U_p := Point{p.x-1, p.y}
    U := G.cells[p.x-1][p.y]
    _, U_seen := seen[U_p]

    R_p := Point{p.x, p.y+1}
    R := G.cells[p.x][p.y+1]
    _, R_seen := seen[R_p]

    B_p := Point{p.x+1, p.y}
    B := G.cells[p.x+1][p.y]
    _, B_seen := seen[B_p]

    L_p := Point{p.x, p.y-1}
    L := G.cells[p.x][p.y-1]
    _, L_seen := seen[L_p]

    if U == 'S' && !U_seen {
        append(&points, U_p)
        return points
    }
    if R == 'S' && !R_seen {
        append(&points, R_p)
        return points
    }
    if B == 'S' && !B_seen {
        append(&points, B_p)
        return points
    }
    if L == 'S' && !L_seen {
        append(&points, L_p)
        return points
    }

    if U != '#' && !U_seen { append(&points, U_p) }
    if R != '#' && !R_seen { append(&points, R_p) }
    if B != '#' && !B_seen { append(&points, B_p) }
    if L != '#' && !L_seen { append(&points, L_p) }
    return points
}
