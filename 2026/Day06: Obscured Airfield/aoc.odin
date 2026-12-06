package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"
import "core:sort"
import "core:math"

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
        coords := make(map[int]Pair)

        // Pick one corner as the origin
        corner: int
        for k, v in graph {
            if len(v) == 2 { corner = k }
        }
        coords[corner] = Pair{x=0, y=0}

        // Assign coordinates to every outer element
        ys := flat(graph, corner)
        a := to_corner(graph, &coords, corner, ys[0], 1, 0)
        b := to_corner(graph, &coords, corner, ys[1], 0, 1)
        for y in flat(graph, a) {
            if y == -1 { continue }
            if _, exists := coords[y]; exists { continue }
            to_corner(graph, &coords, a, y, 0, 1)
        }
        for y in flat(graph, b) {
            if y == -1 { continue }
            if _, exists := coords[y]; exists { continue }
            to_corner(graph, &coords, b, y, 1, 0)
        }

        // For every inner element, if it has at least two neighbors with coordinates
        // infer its own coordinates. Loop to a fixpoint
        inverse := make(map[Pair]int)
        for node, p in coords { inverse[p] = node }
        outer: for {
            for node, xs in graph {
                if len(xs) != 4 { continue }
                if _, exists := coords[node]; exists { continue }
                pin1, pin2 := pin(flat(graph, node), coords)
                if pin1 == -1 || pin2 == -1 { continue }

                infer(&coords, &inverse, node, pin1, pin2)

                if len(coords) == len(graph) { break outer }
            }
        }
        // print_grid(coords)

        // For test1
        // one := Pair{x=11, y=20}
        // two := Pair{x=10, y=22}
        // three := Pair{x=12, y=20}
        // zz := coords[7]

        // For input
        one := Pair{x=47, y=30}
        two := Pair{x=29, y=59}
        three := Pair{x=56, y=35}
        zz := coords[2026]

        aa, bb, cc := coords[1], coords[2], coords[3]
        for rot in 0..<4 {
            for refl in 0..<2 {
                t1 := Pair{x=one.x - aa.x, y=one.y - aa.y}
                t2 := Pair{x=two.x - bb.x, y=two.y - bb.y}
                t3 := Pair{x=three.x - cc.x, y=three.y - cc.y}
                exp_zz := Pair{x=zz.x + t1.x, y=zz.y + t1.y}
                if t1 == t2 && t2 == t3 {
                    fmt.printf("%v,%v\n", exp_zz.x, exp_zz.y)
                    return
                }
                // reflect once, horizontally
                aa = Pair{x=aa.x, y=-aa.y}
                bb = Pair{x=bb.x, y=-bb.y}
                cc = Pair{x=cc.x, y=-cc.y}
                zz = Pair{x=zz.x, y=-zz.y}
            }
            // rotate once, 90 degrees, clockwise
            aa = Pair{x=aa.y, y=-aa.x}
            bb = Pair{x=bb.y, y=-bb.x}
            cc = Pair{x=cc.y, y=-cc.x}
            zz = Pair{x=zz.y, y=-zz.x}
        }
    }
}

infer :: proc(coords: ^map[int]Pair, inverse: ^map[Pair]int, node, pin1, pin2: int) {
    p1, p2 := coords[pin1], coords[pin2]
    if p1.x == p2.x {
        a, b := min(p1.y, p2.y), max(p1.y, p2.y)
        if a + 2 != b { fmt.println(node, p1, p2) }
        assert(a + 2 == b)
        p := Pair{x=p1.x, y=a+1}
        coords[node], inverse[p] = p, node
    } else if p1.y == p2.y {
        a, b := min(p1.x, p2.x), max(p1.x, p2.x)
        assert(a + 2 == b)
        p := Pair{x=a+1, y=p1.y}
        coords[node], inverse[p] = p, node
    } else {
        a, b := Pair{x=p1.x, y=p2.y}, Pair{x=p2.x, y=p1.y}
        _, a_full := inverse[a]
        _, b_full := inverse[b]
        if a_full && ! b_full {
            coords[node], inverse[b] = b, node
        } else if b_full && ! a_full {
            coords[node], inverse[a] = a, node
        }
    }
}

pin :: proc(xs: [4]int, coords: map[int]Pair) -> (int, int) {
    ys, i := [2]int{-1, -1}, 0
    for x in xs {
        if _, exists := coords[x]; exists {
            ys[i] = x
            i += 1
            if i == 2 { break }
        }
    }
    return ys[0], ys[1]
}

flat :: proc(g: map[int]NodeSet, x: int) -> [4]int {
    ys, i := [4]int{-1, -1, -1, -1}, 0
    for y in g[x] {
        ys[i] = y
        i += 1
    }
    return ys
}

to_corner :: proc(g: map[int]NodeSet, coords: ^map[int]Pair, start, w, dx, dy: int) -> int {
    p0 := coords[start]
    p1 := Pair{x=p0.x+dx, y=p0.y+dy}
    coords[w] = p1

    curr := w
    for {
        xs := g[curr]
        if len(xs) == 2 { return curr }
        changed := false
        for x in xs {
            if x == curr { continue }
            if len(g[x]) == 4 { continue }
            if _, exists := coords[x]; exists { continue }

            p1 = Pair{x=p1.x+dx, y=p1.y+dy}
            curr, coords[x], changed = x, p1, true
        }
        if !changed { break }
    }
    return -1
}

print_grid :: proc(coords: map[int]Pair) {
    if len(coords) == 0 do return

    min_x, max_x, min_y, max_y: int
    min_x, max_x = 100000000, 0
    min_y, max_y = 100000000, 0

    for _, p in coords {
        min_x = min(min_x, p.x)
        max_x = max(max_x, p.x)
        min_y = min(min_y, p.y)
        max_y = max(max_y, p.y)
    }

    for y in min_y ..= max_y {
        for x in min_x ..= max_x {
            found := false
            for id, p in coords {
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
