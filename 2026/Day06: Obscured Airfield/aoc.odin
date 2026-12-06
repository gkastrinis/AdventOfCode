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
                    _, exists := set[k]
                    if exists { delete_key(&set, k) }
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
        coordinates[1] = Pair{x=11,y=20}
        coordinates[2] = Pair{x=10,y=22}
        coordinates[3] = Pair{x=12,y=20}
        // For input
        // coordinates[1] = Pair{x=47,y=30}
        // coordinates[2] = Pair{x=29,y=59}
        // coordinates[3] = Pair{x=56,y=35}

        max := 0
        for k, v in graph {
            if k > max { max = k }
            for other, _ in v {
                if other > max { max = other }
            }
        }
        fmt.println(max)
        fmt.println(graph[1])
        fmt.println(graph[2])
        fmt.println(graph[3])
    }
}
