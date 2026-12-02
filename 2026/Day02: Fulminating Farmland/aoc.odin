package main

import "core:fmt"
import "core:math"
import "core:os"

to_ord :: proc(a: u8) -> int {
    switch a {
    case 'r': return 1
    case 'o': return 2
    case 'y': return 3
    case 'g': return 4
    case 'b': return 5
    case 'v': return 6
    case    : return 10
    }
    unreachable()
}

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }
    defer delete(data)

    pattern := []u8{'r', 'o', 'y', 'g', 'b', 'v'}
    distance := 0

    if os.args[2] == "1" {
        curr := 0
        for byte in data {
            if to_ord(byte) == 10 { continue }
            for {
                curr = (curr + 1) % 6
                distance += 1
                if pattern[curr] == byte { break }
            }
        }

    } else {
        counts := make(map[u8]int)
        defer delete(counts)
        for byte in data {
            if to_ord(byte) == 10 { continue }
            _, exists := counts[byte]
            if exists { counts[byte] += 1 }
            else { counts[byte] = 1 }
        }

        val, exists := counts['r']
        if exists {
            distance += 6 * val
            delete_key(&counts, pattern[0])
        }
        pattern[0] = '.'
        curr := 0
        for {
            if len(counts) == 0 { break }
            max_i := 0
            for i in 1..<6 {
                idx := to_idx(curr, i)
                if pattern[idx] == '.' { continue }
                _, exists := counts[pattern[idx]]
                if !exists { continue }
                if i > max_i { max_i = i }
            }
            if max_i == 0 { break }
            idx := to_idx(curr, max_i)
            val, exists := counts[pattern[idx]]
            delete_key(&counts, pattern[idx])
            pattern[idx] = '.'
            distance += max_i
            distance += 6 * (val - 1)
            curr = idx
        }
    }
    fmt.println(distance)
}

to_idx :: proc(curr, i: int) -> int {
    return (curr + i) % 6
}
