package main

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:os"
import "core:sort"

Pair :: struct {
    col: int,
    row: int
}

asc :: proc(a, b:Pair) -> int {
    if a.row != b.row { return a.row - b.row }
    return a.col - b.col
}

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }
    defer delete(data)

    pairs := make([dynamic]Pair)
    defer delete(pairs)
    for line in strings.split_lines(string(data)) {
        if line == "" { break }
        parts := strings.split(line, ",")
        assert( len(parts) == 2 )
        a, a_ok := strconv.parse_int(strings.trim_space(parts[0]))
        b, b_ok := strconv.parse_int(strings.trim_space(parts[1]))
        append(&pairs, Pair{col=a, row=b})
    }

    if os.args[2] == "1" {
        sort.quick_sort_proc(pairs[:], asc)
        // for p in pairs {
        //     fmt.println(p.row, p.col)
        // }
        max_area := 0
        for i in 0..<len(pairs) {
            p1 := pairs[i]
            for j in (i+1)..<len(pairs) {
                p2 := pairs[j]
                width := p2.col - p1.col + 1
                height := p2.row - p1.row + 1
                area := width * height
                if area > max_area { max_area = area }
            }
        }
        fmt.println(max_area)
    }
}
