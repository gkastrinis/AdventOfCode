package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"
import "core:math"

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }

    lines := strings.split_lines(string(data))
    total := len(lines)

    if os.args[2] == "1" {
        acc := 2026
        for line in lines {
            if line == "" { continue }
            parts := strings.split(line, "=")
            fields := strings.fields(parts[1])

            t, idx, sign := 0, 0, 1
            for idx < 3 {
                if fields[idx] == "acc" {
                    t += sign * acc
                } else {
                    v, ok := strconv.parse_int(fields[idx])
                    assert(ok)
                    t += sign * v
                }

                if fields[1] == "-" { sign = -1 }
                idx += 2
            }

            if len(fields) == 7 {
                assert(fields[4] == "acc")
                v, ok := strconv.parse_int(fields[6])
                assert(ok)
                if fields[5] == "<" && acc < v {
                    acc = t
                } else if fields[5] == ">" && acc > v {
                    acc = t
                }
            } else {
                acc = t
            }
        }
        fmt.println(acc)
    } else {
    }
}

