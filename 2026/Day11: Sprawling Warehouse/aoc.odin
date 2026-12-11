package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"
import "core:sort"

Act :: struct {
    acc_sign: int,
    op1: int,
    op1_sign: int,

    has_comp: bool,
    comp_sign: int,
    comp_val: int
}

to_act :: proc(line: string) -> Act {
    fields := strings.fields(strings.split(line, "=")[1])

    act := Act{has_comp = len(fields) == 7}

    idx, sign := 0, 1
    for idx < 3 {
        if fields[idx] == "acc" {
            act.acc_sign = sign
        } else {
            v, ok := strconv.parse_int(fields[idx])
            assert(ok)
            act.op1, act.op1_sign = v, sign
        }
        if fields[1] == "-" { sign = -1 }
        idx += 2
    }

    if act.has_comp {
        assert(fields[4] == "acc")
        v, ok := strconv.parse_int(fields[6])
        assert(ok)
        act.comp_val = v

        if fields[5] == ">" { act.comp_sign = 1 }
        else { act.comp_sign = -1 }
    }
    return act
}

inv :: proc(x: int, act: Act) -> int {
    return act.acc_sign * (x - act.op1_sign * act.op1)
}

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
            act := to_act(line)
            t := acc * act.acc_sign
            t += act.op1 * act.op1_sign
            if !act.has_comp {
                acc = t
                continue
            }
            if (act.comp_sign == 1 && acc > act.comp_val) ||
                (act.comp_sign == -1 && acc < act.comp_val) {
                acc = t
            }
        }
        fmt.println(acc)
    } else {
        candidates := make([dynamic]Range)
        append(&candidates, Range{2026,2026})
        for i in 0..<total {
            line := lines[total-1-i]
            if line == "" { continue }
            act := to_act(line)

            new_candidates := make([dynamic]Range)
            for r in candidates {
                if !act.has_comp {
                    append(&new_candidates, inverse_range(r, act))
                } else {
                    // The comparison is evaluated against the value before the
                    // action. The action branch therefore uses inverse(r), while
                    // the skipped branch keeps values from r unchanged.
                    applied_range := intersect_guard(inverse_range(r, act), act, true)
                    skipped_range := intersect_guard(r, act, false)
                    if applied_range.min <= applied_range.max {
                        append(&new_candidates, applied_range)
                    }
                    if skipped_range.min <= skipped_range.max {
                        append(&new_candidates, skipped_range)
                    }
                }
            }
            delete(candidates)
            candidates = coalesce(new_candidates)
        }
        result := 0
        for r in candidates {
            result += r.max - r.min + 1
        }
        fmt.println(result)
    }
}

Range :: struct {
    min: int,
    max: int,
}

compare_ranges :: proc(a, b: Range) -> int {
    if a.min < b.min { return -1 }
    if a.min > b.min { return 1 }
    if a.max < b.max { return -1 }
    if a.max > b.max { return 1 }
    return 0
}

inverse_range :: proc(r: Range, act: Act) -> Range {
    a := inv(r.min, act)
    b := inv(r.max, act)
    if a <= b { return Range{a, b} }
    return Range{b, a}
}

intersect_guard :: proc(r: Range, act: Act, applied: bool) -> Range {
    out := r
    if act.comp_sign == 1 {
        // Applied is x > c; skipped is x <= c.
        if applied {
            if out.min <= act.comp_val { out.min = act.comp_val + 1 }
        } else {
            if out.max > act.comp_val { out.max = act.comp_val }
        }
    } else {
        // Applied is x < c; skipped is x >= c.
        if applied {
            if out.max >= act.comp_val { out.max = act.comp_val - 1 }
        } else {
            if out.min < act.comp_val { out.min = act.comp_val }
        }
    }
    return out
}

extends :: proc(r: ^Range, x: int) -> bool {
    if r.min <= x && x <= r.max { return true }
    if r.min - 1 == x {
        r.min = x
        return true
    }
    if r.max + 1 == x {
        r.max = x
        return true
    }
    return false
}

insert :: proc(ranges: ^[dynamic]Range, x: int) {
    for &r in ranges {
        if extends(&r, x) { return }
    }
    append(ranges, Range{x, x})
}

remove :: proc(ranges: ^[dynamic]Range, x: int) {
    for r, i in ranges {
        if r.min <= x && x <= r.max {
            ranges[i] = ranges[len(ranges)-1]
            pop(ranges)
            if r.min == r.max { return }
            if x == r.min {
                append(ranges, Range{x+1, r.max})
            } else if x == r.max {
                append(ranges, Range{r.min, x-1})
            } else {
                append(ranges, Range{r.min, x-1})
                append(ranges, Range{x+1, r.max})
            }
            return
        }
    }
}

coalesce :: proc(ranges: [dynamic]Range) -> [dynamic]Range {
    if len(ranges) <= 1 { return ranges }

    sort.quick_sort_proc(ranges[:], compare_ranges)
    merged := make([dynamic]Range)
    current := ranges[0]
    for r in ranges[1:] {
        if r.min <= current.max+1 {
            current.max = max(current.max, r.max)
        } else {
            append(&merged, current)
            current = r
        }
    }
    append(&merged, current)
    delete(ranges)
    return merged
}

to_str :: proc(r: Range) -> string {
    if r.min != r.max { return fmt.tprintf("%v..%v", r.min, r.max) }
    return fmt.tprintf("%v", r.min)
}

pprint :: proc(ranges: [dynamic]Range) {
    for r in ranges {
        fmt.print(to_str(r), "  ")
    }
    fmt.println()
}

Void :: struct {}
