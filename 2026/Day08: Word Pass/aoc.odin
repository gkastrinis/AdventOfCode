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
        pw_start += 100000000000000
        offset := len(seed)
        for i in (pw_start-1)..<(pw_start-1+pw_len) {
            find_rune(seed, offset, i)
        }
        fmt.println()
    }
}

to_seg :: proc(offset, target: int) -> int {
    if target < offset { return 0 }
    return int((math.sqrt(f64(1 + 8*(target-offset))) - 1) / 2) + 1
}

seg_bounds :: proc(offset, seg: int) -> (start, stop: int) {
    start = offset + (seg-1)*seg/2
    stop = offset + seg*(seg+1)/2 - 1
    return
}

find_rune :: proc(seed: string, offset, idx: int) {
    if idx < 0 { return }
    seg := to_seg(offset, idx)
    _, stop := seg_bounds(offset, seg)
    pos := seg - 1 + (stop - idx)
    if pos < offset {
        if pos < 0 { panic("????") }
        fmt.print(rune(seed[pos]))
    } else {
        find_rune(seed, offset, pos)
    }
}
