package main

import "core:fmt"
import "core:strings"
import "core:os"

match :: proc(p: []u8, s: string) -> bool {
    p_sz, s_sz := len(p), len(s)
    if p_sz < s_sz { return false }
    for i in 0..<s_sz {
        if p[i] == '?' && s[i] == '?' {
            continue
        } else if p[i] == '?' {
            p[i] = s[i]
        } else if s[i] == '?' {
            continue
        } else if p[i] != s[i] {
            return false
        }
    }
    return true
}

solve :: proc(line: string) -> int {
    sz := len(line)
    if sz == 0 { return 0 }
    outer: for w in 1..=sz {
        pattern := make([]u8, w)
        copy(pattern, line[:w])
        defer delete(pattern)

        times := (sz + w - 1) / w
        for i in 1..<times {
            sub := line[(w*i):min((w*i)+w, sz)]
            if !match(pattern, sub) { continue outer }
        }
        return w
    }
    return 0
}

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }
    defer delete(data)

    if os.args[2] == "1" {
        result := 0
        lines := strings.split_lines(string(data))
        for line in lines {
            result += solve(line)
        }
        fmt.println(result)
    } else {
        n := 0
        for c in data {
            if c != '\n' && c != '\r' {
                data[n] = c
                n += 1
            }
        }
        fmt.println(solve(string(data[:n])))
    }
}
