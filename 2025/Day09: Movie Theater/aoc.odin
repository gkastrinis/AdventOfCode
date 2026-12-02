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

flood :: proc(grid: [dynamic]u8, w, h, col, row: int) {
    if col < 0 || col >= w { return }
    if row < 0 || row >= h { return }
    idx := row*w + col
    if grid[idx] != 0 { return }
    grid[idx] = 3
    flood(grid, w, h, col+1, row)
    flood(grid, w, h, col-1, row)
    flood(grid, w, h, col, row+1)
    flood(grid, w, h, col, row-1)
}

is_empty :: proc(grid: [dynamic]u8, w, h, col, row: int) -> (int, bool) {
    if col < 0 || col >= w { return 0, false }
    if row < 0 || row >= h { return 0, false }
    idx := row * w + col
    if grid[idx] != 0 { return 0, false }
    return idx, true
}

flood2 :: proc(grid: [dynamic]u8, w, h, col, row: int) {
    idx, ok := is_empty(grid, w, h, col, row)
    if !ok { return }
    working_list := [dynamic]int{}
    append(&working_list, idx)
    grid[idx] = 3

    for i := 0; i < len(working_list); i += 1 {
        curr := working_list[i]
        curr_col := curr % w
        curr_row := curr / w
        fmt.println(curr_col, curr_row)

        neighbors := [4]Pair{{curr_col+1, curr_row}, {curr_col-1, curr_row}, {curr_col, curr_row+1}, {curr_col, curr_row-1}}
        for neighbor, _ in neighbors {
            next_idx, next_ok := is_empty(grid, w, h, neighbor.col, neighbor.row)
            if next_ok {
                grid[next_idx] = 3
                append(&working_list, next_idx)
            }
        }
    }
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
    } else {
        max_int := int(0x7fffffffffffffff)
        min_row, min_col, max_row, max_col := max_int, max_int, 0, 0
        for p in pairs {
            // fmt.println(p)
            if p.row < min_row { min_row = p.row }
            if p.col < min_col { min_col = p.col }
            if p.row > max_row { max_row = p.row }
            if p.col > max_col { max_col = p.col }
        }

        width := max_col - min_col + 1
        height := max_row - min_row + 1
        grid := make([dynamic]u8, width * height)
        fmt.println(min_row, min_col, max_row, max_col, width, height)
        defer delete(grid)

        append(&pairs, pairs[0])
        prev := pairs[0]
        grid[(prev.col - min_col) + ((prev.row - min_row) * width)] = u8(1)
        for i in 1..<len(pairs) {
            p := pairs[i]
            grid[(p.col - min_col) + ((p.row - min_row) * width)] = u8(1)
            if prev.row == p.row {
                start, stop := min(prev.col, p.col), max(prev.col, p.col)
                for j in start+1..<stop {
                    grid[((p.row - min_row) * width) + (j - min_col)] = u8(2)
                }
            } else if prev.col == p.col {
                start, stop := min(prev.row, p.row), max(prev.row, p.row)
                for j in start+1..<stop {
                    grid[((j - min_row) * width) + (p.col - min_col)] = 2
                }
            } else {
                panic("Unexpected")
            }
            prev = p
        }

        for i in 0..<height {
            flood2(grid, width, height, 0, i)
            flood2(grid, width, height, width-1, i)
        }
        for i in 1..<width-1 {
            flood2(grid, width, height, i, 0)
            flood2(grid, width, height, i, height-1)
        }
        for i in 0..<len(grid) {
            if grid[i] == 0 { grid[i] = 2 }
        }
        // for i, idx in grid {
        //     if i == 3 { fmt.print('.') }
        //     else { fmt.print(i) }
        //     if idx % width == (width-1) { fmt.println() }
        // }

        max_area := 0
        for i in 0..<len(pairs) {
            p1 := pairs[i]
            for j in (i+1)..<len(pairs) {
                p2 := pairs[j]
                w := p2.col - p1.col + 1
                h := p2.row - p1.row + 1
                is_ok := true
                for r in (p1.row-min_row)..<p2.row {
                    for c in (p1.col-min_col)..<p2.col {
                        if grid[r*width + c] == 3 {
                            is_ok = false
                            break
                        }
                    }
                    if !is_ok { break }
                }
                if !is_ok { continue }
                area := w * h
                // if area > max_area { max_area = area ; fmt.println(max_area, w, h, p1, p2)}
                if area > max_area { max_area = area }
            }
        }
        fmt.println(max_area)
    }
}
