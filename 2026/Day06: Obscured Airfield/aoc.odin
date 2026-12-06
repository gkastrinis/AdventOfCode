package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"

Void :: struct {}
NodeSet :: map[int]Void

Pair :: struct {
    x: int,
    y: int
}

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }

    graph := make(map[int]NodeSet)
    lines := strings.split_lines(string(data))
    for line in lines {
        if line == "" { continue }
        parts := strings.split(line, "-")
        from, ok1 := strconv.parse_int(parts[0])
        assert(ok1)
        nodes := strings.split(parts[1], ",")
        set, exists1 := graph[from]
        if !exists1 { set = make(NodeSet) }
        for node in nodes {
            to, ok := strconv.parse_int(node)
            set[to] = Void{}
            other_set, exists2 := graph[to]
            if !exists2 { other_set = make(NodeSet) }
            other_set[from] = Void{}
            graph[to] = other_set
        }
        graph[from] = set
    }

    if os.args[2] == "1" {
        max := 4
        for {
            to_remove := make(map[int]Void)
            for k, v in graph {
                if len(v) != max { to_remove[k] = Void{} }
            }
            for k, _ in to_remove {
                delete_key(&graph, k)
                for other, &set in graph {
                    if _, exists := set[k]; exists { delete_key(&set, k) }
                }
            }
            new_max := 0
            for k, v in graph {
                if len(v) > new_max { new_max = len(v) }
            }
            max = new_max
            if max == 1 || len(graph) == 1 { break }
        }
        for k, _ in graph { fmt.println(k) }

    } else {
        coordinates := make(map[int]Pair)
        // For test1
        // coordinates[1] = Pair{x=11, y=20}
        // coordinates[2] = Pair{x=10, y=22}
        // coordinates[3] = Pair{x=12, y=20}
        // For input
        // coordinates[1] = Pair{x=47, y=30}
        // coordinates[2] = Pair{x=29, y=59}
        // coordinates[3] = Pair{x=56, y=35}

        corner := 1
        // corner := len(graph) + 10000000
        // for k, v in graph {
        //     if len(v) == 2 && k < corner { corner = k }
        // }
        coordinates[corner] = Pair{x=0, y=0}
        ys := flat(graph, corner)
        fmt.println(corner, ys)
        a := to_corner(graph, &coordinates, corner, ys[0], 1, 0)
        b := to_corner(graph, &coordinates, corner, ys[1], 0, 1)
        for y in flat(graph, a) {
            if _, exists := coordinates[y]; exists { continue }
            to_corner(graph, &coordinates, a, y, 0, 1)
        }
        for y in flat(graph, b) {
            if _, exists := coordinates[y]; exists { continue }
            to_corner(graph, &coordinates, b, y, 1, 0)
        }
        print_grid(coordinates)
    }
}

flat :: proc(g: map[int]NodeSet, x: int) -> [2]int {
    ys, i := [2]int{0, 0}, 0
    for y in g[x] {
        ys[i] = y
        i += 1
    }
    return ys
}

to_corner :: proc(g: map[int]NodeSet, coord: ^map[int]Pair, start, w, dx, dy: int) -> int {
    p0 := coord[start]
    p1 := Pair{x=p0.x+dx, y=p0.y+dy}
    coord[w] = p1

    curr := w
    for {
        xs := g[curr]
        if len(xs) == 2 { return curr }
        changed := false
        for x in xs {
            if x == curr { continue }
            if len(g[x]) == 4 { continue }
            if _, exists := coord[x]; exists { continue }

            p1 = Pair{x=p1.x+dx, y=p1.y+dy}
            curr, coord[x], changed = x, p1, true
        }
        if !changed { break }
    }
    return -1
}

print_grid :: proc(coordinates: map[int]Pair) {
    if len(coordinates) == 0 do return

    min_x, max_x, min_y, max_y: int
    min_x, max_x = 100000000, 0
    min_y, max_y = 100000000, 0

    for _, p in coordinates {
        min_x = min(min_x, p.x)
        max_x = max(max_x, p.x)
        min_y = min(min_y, p.y)
        max_y = max(max_y, p.y)
    }

    for y in min_y ..= max_y {
        for x in min_x ..= max_x {
            found := false
            for id, p in coordinates {
                if p.x == x && p.y == y {
                    fmt.printf("%2d ", id)
                    found = true
                    break
                }
            }
            if !found do fmt.printf(" . ")
        }
        fmt.println()
    }
}
