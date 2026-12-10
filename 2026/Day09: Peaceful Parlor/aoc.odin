package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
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

    data2, _ := os.read_entire_file("exp1", context.allocator)
    lines2 := strings.split_lines(string(data2))
    if len(lines2) > 0 && lines2[len(lines2)-1] == "" {
        lines2 = lines2[:len(lines2)-1]
    }
    G2 := make([][]u8, len(lines2))
    for line, i in lines2 {
        row := make([]u8, len(line))
        copy(row, transmute([]u8)line)
        G2[i] = row
    }

    if os.args[2] == "1" {
        part1(&G)
        fmt.println(time(G))
    } else {
        part1(&G)
        // print_g(G)
        fill(&G, 0, 1, .R, 0)
        // comp(G, G2)
        if test(G) { fmt.println(time(G)) }
    }
}

part1 :: proc(G: ^[][]u8) {
    for {
        changed := false
        for row, i in G {
            for col, j in row {
                if col != '.' { continue }
                L, U, R, B := at(G^,i,j-1), at(G^,i-1,j), at(G^,i,j+1), at(G^,i+1,j)
                if bad_l(L) && bad_u(U) && ok_r(R) && ok_b(B) { G[i][j] = 'F' }
                else if bad_u(U) && bad_r(R) && ok_l(L) && ok_b(B) { G[i][j] = '7' }
                else if bad_r(R) && bad_b(B) && ok_l(L) && ok_u(U) { G[i][j] = 'J' }
                else if bad_b(B) && bad_l(L) && ok_u(U) && ok_r(R) { G[i][j] = 'L' }
                else if bad_l(L) && bad_r(R) && ok_u(U) && ok_b(B) { G[i][j] = '|' }
                else if bad_u(U) && bad_b(B) && ok_l(L) && ok_r(R) { G[i][j] = '-' }
                else if con_r(R) && con_b(B) { G[i][j] = 'F' }
                else if con_l(L) && con_b(B) { G[i][j] = '7' }
                else if con_l(L) && con_u(U) { G[i][j] = 'J' }
                else if con_r(R) && con_u(U) { G[i][j] = 'L' }
                else if con_u(U) && con_b(B) { G[i][j] = '|' }
                else if con_l(L) && con_r(R) { G[i][j] = '-' }
                else { continue }
                changed = true
            }
        }
        if !changed { break }
    }
}

test :: proc(G: [][]u8) -> bool {
    for row in G {
        for col in row {
            if col == '.' { return false }
        }
    }
    return true
}

Dir :: enum { L, U, R, B }

move :: proc(x: u8, i, j: int, dir: Dir) -> (int, int, Dir) {
    switch dir {
    case .L:
        if x == '-' { return coord(i, j, .L), .L }
        if x == 'L' { return coord(i, j, .U), .U }
        if x == 'F' { return coord(i, j, .B), .B }
    case .R:
        if x == '-' { return coord(i, j, .R), .R }
        if x == 'J' { return coord(i, j, .U), .U }
        if x == '7' { return coord(i, j, .B), .B }
    case .U:
        if x == '|' { return coord(i, j, .U), .U }
        if x == '7' { return coord(i, j, .L), .L }
        if x == 'F' { return coord(i, j, .R), .R }
    case .B:
        if x == '|' { return coord(i, j, .B), .B }
        if x == 'J' { return coord(i, j, .L), .L }
        if x == 'L' { return coord(i, j, .R), .R }
    }
    return -1, -1, .L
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

fill :: proc(G: ^[][]u8, i, j: int, dir: Dir, empty: int) -> bool {
    if i == -1 || i == len(G^) || j == -1 || j == len(G^[0]) { return false }

    // fmt.println(i, j, dir)
    // print_g(G^)
    if i == 0 && j == 0 && dir == .U { return test(G^) }
    C := G^[i][j]
    if C != '.' {
        if C == '#' { return false }
        return fill(G, move(C, i, j, dir), 0)
    }
    if empty >= 3 { return false }

    L, U, R, B := at(G^,i,j-1), at(G^,i-1,j), at(G^,i,j+1), at(G^,i+1,j)
    switch dir {
    case .L:
        if ok_u(U) && !con_l(L) && !con_b(B) {
            G[i][j] = 'L'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        if ok_b(B) && !con_l(L) && !con_u(U) {
            G[i][j] = 'F'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        if ok_l(L) && !con_u(U) && !con_b(B) {
            G[i][j] = '-'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        G[i][j] = C

    case .R:
        if ok_u(U) && !con_r(R) && !con_b(B) {
            G[i][j] = 'J'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        if ok_b(B) && !con_r(R) && !con_u(U) {
            G[i][j] = '7'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        if ok_r(R) && !con_u(U) && !con_b(B) {
            G[i][j] = '-'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        G[i][j] = C

    case .U:
        if ok_l(L) && !con_r(R) && !con_u(U) {
            G[i][j] = '7'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        if ok_r(R) && !con_l(L) && !con_u(U) {
            G[i][j] = 'F'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        if ok_u(U) && !con_l(L) && !con_r(R) {
            G[i][j] = '|'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        G[i][j] = C

    case .B:
        if ok_l(L) && !con_r(R) && !con_b(B) {
            G[i][j] = 'J'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        if ok_r(R) && !con_l(L) && !con_b(B) {
            G[i][j] = 'L'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        if ok_b(B) && !con_l(L) && !con_r(R) {
            G[i][j] = '|'
            if fill(G, move(G[i][j], i, j, dir), empty+1) { return true }
        }
        G[i][j] = C
    }

    return false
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

display_glyph :: proc(x: u8) -> rune {
    // return rune(x)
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

base_time :: proc(x: u8) -> int {
    switch x {
    case '|': return 2
    case '-': return 3
    case 'F': return 5
    case '7': return 7
    case 'L': return 11
    case 'J': return 13
    }
    return 0
}

time :: proc(G: [][]u8) -> (t: int) {
    for i in 0..<len(G) {
        for j in 0..<len(G[i]) {
            fact := 1 + i + j * 1000
            t += fact * base_time(G[i][j])
        }
    }
    return
}

print_g :: proc(G: [][]u8) {
    for i in 0..<len(G) {
        for j in 0..<len(G[i]) {
            fmt.print(display_glyph(G[i][j]))
        }
        fmt.println()
    }
    fmt.println()
}
