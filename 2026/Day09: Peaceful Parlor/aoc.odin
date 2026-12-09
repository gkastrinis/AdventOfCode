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

    // data2, _ := os.read_entire_file("exp3", context.allocator)
    // lines2 := strings.split_lines(string(data2))
    // if len(lines2) > 0 && lines2[len(lines2)-1] == "" {
    //     lines2 = lines2[:len(lines2)-1]
    // }
    // G2 := make([][]u8, len(lines2))
    // for line, i in lines2 {
    //     row := make([]u8, len(line))
    //     copy(row, transmute([]u8)line)
    //     G2[i] = row
    // }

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
        // comp(G, G2)
    }
    // for row in G { fmt.println(string(row)) }
    // fmt.println()
    fmt.println(time(G))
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

// comp :: proc(g, g2: [][]u8) {
//     missing := 0
//     for i in 0..<len(g) {
//         for j in 0..<len(g[i]) {
//             if g[i][j] == g2[i][j] {
//                 fmt.print(rune(g[i][j]))
//             } else if g[i][j] == '.' {
//                 fmt.printf("\x1b[33m%v\x1b[0m", rune(g2[i][j]))
//                 missing += 1
//             } else {
//                 fmt.printf("\x1b[31m%v\x1b[0m", rune(g[i][j]))
//             }
//         }
//         fmt.println()
//     }
//     fmt.println(missing)
//     fmt.println()
// }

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
