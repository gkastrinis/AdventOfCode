package main

import "core:fmt"
import "core:strings"
import "core:os"

is_tree :: proc(lines: []string, h, w, row, col: int) -> bool {
    return row >= 0 && row < h && col >= 0 && col < w && lines[row][col] == '#'
}

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }
    defer delete(data)

    input := strings.trim_right(string(data), "\r\n")
    lines := strings.split_lines(input)
    defer delete(lines)

    squares, h, w := 0, len(lines), len(lines[0])
    for i in 0..<h {
        for j in 0..<(w-1) {
            if !is_tree(lines, h, w, i, j) { continue }

            if os.args[2] == "1" {
                for x in j+1..<w {
                    d := x - j
                    if is_tree(lines, h, w, i, x) &&
                        is_tree(lines, h, w, i+d, j) &&
                        is_tree(lines, h, w, i+d, x) { squares += 1 }
                }

            } else {
                for x in i..<h {
                    for y in j+1..<w {
                        d1, d2 := y - j, x - i
                        if is_tree(lines, h, w, x, y) &&
                            is_tree(lines, h, w, x+d1, y-d2) &&
                            is_tree(lines, h, w, i+d1, j-d2) { squares += 1 }
                    }
                }
            }
        }
    }
    fmt.println(squares)
}
