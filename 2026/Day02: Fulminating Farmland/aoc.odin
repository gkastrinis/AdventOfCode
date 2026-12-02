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

    pattern := "roygbv"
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
        fmt.println(counts)

        curr := 0
        off, dir := 5, 1
        val, exists := counts[pattern[curr]]
        if exists {
            distance += 6 * val
            delete_key(&counts, pattern[curr])
        }

        prev := 0
        for {
            prev_byte := pattern[curr]
            fmt.println(counts, distance, rune(prev_byte), curr, off, dir)

            for {
                val, exists := counts[pattern[curr + (off * dir)]]
                fmt.println("check", curr, off * dir, exists)
                if exists {
                    distance += math.abs(to_ord(prev_byte) - to_ord(pattern[curr + (off * dir)]))
                    distance += 6 * (val - 1)
                    delete_key(&counts, pattern[curr])
                    break
                }
                off -= 1
                if off == prev { break }
            }

            prev = curr
            curr += off * dir
            dir *= -1
            off = math.abs(curr - prev) + dir
            fmt.println(">>>>", prev, curr, off, dir)
            if off <= 0 { break }
        }
    }
    fmt.println(distance)
}
