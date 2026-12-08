package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"
import "core:sort"
import "core:math"

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }

    lines := strings.split_lines(string(data))
    seed := strings.fields(lines[0])[1]
    pw_start, ok1 := strconv.parse_int(strings.fields(lines[1])[2])
    pw_len, ok2 := strconv.parse_int(strings.fields(lines[2])[2])
    assert(ok1 && ok2)

    if os.args[2] == "1" {
        buffer_len := pw_start + pw_len - 1
        buffer := make([]u8, buffer_len)
        copy(buffer[:], transmute([]u8)seed)
        step, copy_idx, idx := 1, 0, len(seed)
        outer1: for {
            for j in 0..<step {
                if idx+j >= buffer_len { break outer1 }
                buffer[idx+j] = buffer[copy_idx+step-1-j]
            }
            step, copy_idx, idx = step+1, copy_idx+1, idx+step
        }
        fmt.println(string(buffer[pw_start-1:]))

    } else {
        // pw_start += 100000000000000
        pw := make([]u8, pw_len)
        offset := len(seed)
        // for i in (pw_start-1)..<(pw_start-1+pw_len) {
        for i in 59..=71 {
            seg := to_seg(offset, i)
            fmt.print("@", i, "->", seg)
            start, end := seg_bounds(offset, seg)
            fmt.println("->", start, end)
            fmt.println(seg_bounds(offset, to_seg(offset, start)))
            fmt.println(seg_bounds(offset, to_seg(offset, end)))
        }
        fmt.println(seg_bounds(offset, to_seg(offset, 11)))
    }
}

to_seg :: proc(offset, target: int) -> int {
    if target < offset { return 0 }
    return int((math.sqrt(f64(1 + 8*(target-offset))) - 1) / 2) + 1
}

seg_bounds :: proc(offset, seg: int) -> (start, end: int) {
    start = offset + (seg-1)*seg/2
    end = offset + seg*(seg+1)/2 - 1
    return
}

find_rune :: proc(seed: string, seed_len, idx: int) -> rune {
    return '*'
}
