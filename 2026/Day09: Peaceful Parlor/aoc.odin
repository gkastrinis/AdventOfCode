package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"

to_grid :: proc(path: string) -> [][]u8 {
    data, err := os.read_entire_file(path, context.allocator)
    if err != nil {
        fmt.println(err)
        panic("Error")
    }
    lines := strings.split_lines(string(data))
    if len(lines) > 0 && lines[len(lines)-1] == "" {
        lines = lines[:len(lines)-1]
    }
    G := make([][]u8, len(lines))
    for line, i in lines {
        row := make([]u8, len(line))
        copy(row, transmute([]u8)line)
        G[i] = row
    }
    return G
}

at :: proc(G: [][]u8, i, j: int) -> u8 {
    if i == -1 || i == len(G) || j == -1 || j == len(G[0]) { return '#' }
    return G[i][j]
}

bad_l :: proc(x: u8) -> bool { return x == '#' || x == '7' || x == 'J' || x == '|' }
bad_u :: proc(x: u8) -> bool { return x == '#' || x == 'J' || x == 'L' || x == '-' }
bad_r :: proc(x: u8) -> bool { return x == '#' || x == 'L' || x == 'F' || x == '|' }
bad_b :: proc(x: u8) -> bool { return x == '#' || x == 'F' || x == '7' || x == '-' }

ok_l :: proc(x: u8) -> bool { return x == '.' || x == '-' || x == 'L' || x == 'F' }
ok_u :: proc(x: u8) -> bool { return x == '.' || x == '|' || x == 'F' || x == '7' }
ok_r :: proc(x: u8) -> bool { return x == '.' || x == '-' || x == '7' || x == 'J' }
ok_b :: proc(x: u8) -> bool { return x == '.' || x == '|' || x == 'J' || x == 'L' }

con_l :: proc(x: u8) -> bool { return x == 'L' || x == 'F' || x == '-' }
con_u :: proc(x: u8) -> bool { return x == 'F' || x == '7' || x == '|' }
con_r :: proc(x: u8) -> bool { return x == '7' || x == 'J' || x == '-' }
con_b :: proc(x: u8) -> bool { return x == 'J' || x == 'L' || x == '|' }

display_glyph :: proc(x: u8) -> rune {
    switch x {
    case 'F': return '┌'
    case '7': return '┐'
    case 'J': return '┘'
    case 'L': return '└'
    case '|': return '│'
    case '-': return '─'
    case '#': return '█'
    }
    return rune(x)
}

print_g :: proc(G: [][]u8, i0: int = -1, j0: int = -1) {
    for i in 0..<len(G) {
        for j in 0..<len(G[i]) {
            if i == i0 && j == j0 { fmt.print("\x1b[32m") }
            fmt.print(display_glyph(G[i][j]))
            fmt.print("\x1b[0m")
        }
        fmt.println()
    }
    fmt.println()
}

comp :: proc(g, g2: [][]u8) {
    for i in 0..<len(g) {
        for j in 0..<len(g[i]) {
            if g[i][j] == g2[i][j] {
                fmt.print(display_glyph(g[i][j]))
            } else if g[i][j] == '.' {
                fmt.printf("\x1b[33m%v\x1b[0m", display_glyph(g2[i][j]))
            } else {
                fmt.printf("\x1b[31m%v\x1b[0m", display_glyph(g[i][j]))
            }
        }
        fmt.println()
    }
    fmt.println()
}

time :: proc(G: [][]u8) -> (t: int) {
    for i in 0..<len(G) {
        for j in 0..<len(G[i]) {
            base := 0
            switch G[i][j] {
            case '|': base = 2
            case '-': base = 3
            case 'F': base = 5
            case '7': base = 7
            case 'L': base = 11
            case 'J': base = 13
            }
            t += (1 + i + j * 1000) * base
        }
    }
    return
}

main :: proc() {
    G := to_grid(os.args[1])
    for {
        changed := false
        for row, i in G {
            for col, j in row {
                if col != '.' { continue }
                L, U, R, B := at(G,i,j-1), at(G,i-1,j), at(G,i,j+1), at(G,i+1,j)
                if bad_l(L) && bad_u(U) && ok_r(R) && ok_b(B) { G[i][j] = 'F' }
                else if bad_u(U) && bad_r(R) && ok_l(L) && ok_b(B) { G[i][j] = '7' }
                else if bad_r(R) && bad_b(B) && ok_l(L) && ok_u(U) { G[i][j] = 'J' }
                else if bad_b(B) && bad_l(L) && ok_u(U) && ok_r(R) { G[i][j] = 'L' }
                else if bad_l(L) && bad_r(R) && ok_u(U) && ok_b(B) { G[i][j] = '|' }
                else if bad_u(U) && bad_b(B) && ok_l(L) && ok_r(R) { G[i][j] = '-' }
                else if con_r(R) && con_b(B) && !con_l(L) && !con_u(U) { G[i][j] = 'F' }
                else if con_l(L) && con_b(B) && !con_u(U) && !con_r(R) { G[i][j] = '7' }
                else if con_l(L) && con_u(U) && !con_r(R) && !con_b(B) { G[i][j] = 'J' }
                else if con_r(R) && con_u(U) && !con_l(L) && !con_b(B) { G[i][j] = 'L' }
                else if con_u(U) && con_b(B) && !con_l(L) && !con_r(R) { G[i][j] = '|' }
                else if con_l(L) && con_r(R) && !con_u(U) && !con_b(B) { G[i][j] = '-' }
                else { continue }
                changed = true
            }
        }
        if !changed { break }
    }

    if os.args[2] == "1" {
        fmt.println(time(G))
    } else {
        if solve(&G, count_dots(G), count_hashes(G)) { fmt.println(time(G)) }
        if len(os.args) >= 4 { comp(G, to_grid(os.args[3])) }
    }
}

Dir :: enum { L, U, R, B }

count_dots :: proc(G: [][]u8) -> int {
    count := 0
    for row in G {
        for cell in row {
            if cell == '.' { count += 1 }
        }
    }
    return count
}

solve :: proc(G: ^[][]u8, remaining, hash_count: int) -> bool {
    status := circuit_status(G^, remaining, hash_count)
    if remaining == 0 { return status == .Complete }
    if status != .Open { return false }
    return solve_inner(G, remaining, hash_count)
}

solve_inner :: proc(G: ^[][]u8, remaining, hash_count: int) -> bool {
    best_i, best_j, best_shapes, best_count := -1, -1, [6]u8{}, 7
    for row, i in G^ {
        for x, j in row {
            if x != '.' { continue }
            shapes, count := candidate_shapes(G^, i, j)
            if count == 0 { return false }
            if count < best_count {
                best_i, best_j, best_shapes, best_count = i, j, shapes, count
            }
        }
    }

    for k in 0..<best_count {
        G[best_i][best_j] = best_shapes[k]
        status := circuit_status(G^, remaining-1, hash_count)
        if status == .Complete { return true }
        if status == .Open {
            if solve_inner(G, remaining-1, hash_count) { return true }
        }
        G[best_i][best_j] = '.'
    }
    return false
}

count_hashes :: proc(G: [][]u8) -> int {
    count := 0
    for row in G {
        for cell in row {
            if cell == '#' { count += 1 }
        }
    }
    return count
}

candidate_shapes :: proc(G: [][]u8, i, j: int) -> ([6]u8, int) {
    shapes: [6]u8
    count := 0
    for k in 0..<6 {
        if candidate_fits(G, i, j, shape_at(k)) {
            shapes[count] = shape_at(k)
            count += 1
        }
    }
    return shapes, count
}

shape_at :: proc(k: int) -> u8 {
    switch k {
    case 0: return 'F'
    case 1: return '7'
    case 2: return 'J'
    case 3: return 'L'
    case 4: return '|'
    case 5: return '-'
    }
    unreachable()
}

candidate_fits :: proc(G: [][]u8, i, j: int, shape: u8) -> bool {
    for dir in Dir {
        ni, nj := coord(i, j, dir)
        neighbor := at(G, ni, nj)
        if neighbor == '.' { continue }
        if opens(shape, dir) != opens(neighbor, opposite(dir)) { return false }
    }
    return true
}

coord :: proc(i, j: int, dir: Dir) -> (int, int) {
    switch dir {
    case .L: return i, j-1
    case .R: return i, j+1
    case .U: return i-1, j
    case .B: return i+1, j
    }
    unreachable()
}

opens :: proc(x: u8, dir: Dir) -> bool {
    switch dir {
    case .L: return x == '7' || x == 'J' || x == '-'
    case .U: return x == 'J' || x == 'L' || x == '|'
    case .R: return x == 'F' || x == 'L' || x == '-'
    case .B: return x == 'F' || x == '7' || x == '|'
    }
    return false
}

opposite :: proc(dir: Dir) -> Dir {
    switch dir {
    case .L: return .R
    case .U: return .B
    case .R: return .L
    case .B: return .U
    }
    unreachable()
}

circuit_status :: proc(G: [][]u8, remaining, hash_count: int) -> Circuit_Status {
    h, w := len(G), len(G[0])
    seen := make([]bool, h*w)
    stack := make([dynamic]int)
    dirs := [4]Dir{.L, .U, .R, .B}
    for row, i in G {
        for x, j in row {
            if x == '.' || x == '#' { continue }
            start := i*w+j
            if seen[start] { continue }
            clear(&stack)
            append(&stack, start)
            seen[start] = true
            vertices, degree_sum := 0, 0
            for len(stack) > 0 {
                id := pop(&stack)
                ci, cj := id/w, id%w
                vertices += 1
                for dir in dirs {
                    ni, nj := coord(ci, cj, dir)
                    if ni < 0 || ni >= h || nj < 0 || nj >= w { continue }
                    neighbor := G[ni][nj]
                    if neighbor == '.' || neighbor == '#' { continue }
                    if !opens(G[ci][cj], dir) || !opens(neighbor, opposite(dir)) { continue }
                    degree_sum += 1
                    next := ni*w+nj
                    if !seen[next] {
                        seen[next] = true
                        append(&stack, next)
                    }
                }
            }
            if degree_sum/2 >= vertices {
                delete(seen)
                delete(stack)
                if vertices+hash_count == h*w { return .Complete }
                if remaining > 0 { return .Closed }
                return .Invalid
            } else if remaining == 0 {
                delete(seen)
                delete(stack)
                return .Invalid
            }
        }
    }
    delete(seen)
    delete(stack)
    if remaining > 0 { return .Open }
    return .Invalid
}

Circuit_Status :: enum { Open, Closed, Complete, Invalid }



