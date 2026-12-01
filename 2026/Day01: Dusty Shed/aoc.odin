package main

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:os"
import "core:sort"

Pair :: struct {
    val: int,
    count: int
}

asc :: proc(a, b: Pair) -> int { return a.count - b.count }
desc :: proc(a, b: Pair) -> int { return b.count - a.count }

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }
    defer delete(data)

    numbers := make(map[int]int)
    defer delete(numbers)
    for token in strings.fields(string(data)) {
        n, ok := strconv.parse_int(token)
        if ok {
            val, exists := numbers[n]
            if exists { numbers[n] = val + 1 }
            else { numbers[n] = 1 }
        }
    }

    pairs := make([dynamic]Pair)
    defer delete(pairs)
    for val, count in numbers {
        append(&pairs, Pair{val=val, count=count})
    }
    if os.args[2] == "1" {
        sort.quick_sort_proc(pairs[:], desc)
    } else {
        sort.quick_sort_proc(pairs[:], asc)
    }

    fmt.println(pairs[0].val * pairs[1].val * pairs[2].val)
}
