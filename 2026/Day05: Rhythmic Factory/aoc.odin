package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"

ActionKind :: enum {
    Val, Times, Div, Repl, Oct, Bksp
}

Action :: struct {
    kind: ActionKind,
    op1: int,
    op2: int,
}

Void :: struct {}

solve :: proc(actions: [dynamic]Action, part: int) -> int {
    vals := make(map[int]Void)
    defer delete(vals)
    vals[0] = {}

    if part == 1 {
        solve_step(actions, &vals, part)
        solve_step(actions, &vals, part)
        solve_step(actions, &vals, part)
    } else {
        for i := 1 ; ; i += 1 {
            before := len(vals)
            solve_step(actions, &vals, part)
            after := len(vals)
            if before == after { break }
        }
    }

    result := 0
    for val, _ in vals {
        result += val
    }
    return result
}

one_step :: proc(act: Action, val: int) -> int {
    switch act.kind {
    case .Val:
        return 10 * val + act.op1
    case .Times:
        return val * act.op1
    case .Div:
        return val / act.op1
    case .Repl:
        curr, val2, pow := val, 0, 1
        for {
            a, b := curr / 10, curr % 10
            if b == act.op1 {
                val2 = act.op2 * pow + val2
            } else {
                val2 = b * pow + val2
            }
            curr, pow = a, pow * 10
            if a == 0 { break }
        }
        return val2
    case .Oct:
        curr, val2, pow := val, 0, 1
        for {
            a, b := curr / 8, curr % 8
            val2 = val2 + b * pow
            curr, pow = a, pow * 10
            if a == 0 { break }
        }
        return val2
    case .Bksp:
        return val / 10
    }
    unreachable()
}

solve_step :: proc(actions: [dynamic]Action, vals: ^map[int]Void, part: int) {
    vals_copy := make(map[int]Void)
    defer delete(vals_copy)
    for v, _ in vals^ {
        vals_copy[v] = {}
    }

    for v, _ in vals_copy {
        for i in 0..<len(actions) {
            val2 := one_step(actions[i], v)
            if part == 2 && val2 > 9999 { continue }
            vals^[val2] = Void{}
        }
    }
}

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }
    defer delete(data)

    line := strings.split_lines(string(data))[0]
    actions := [dynamic]Action{}
    parts := strings.fields(line)
    for part in parts {
        p := part[1:len(part)-1]
        if p[0] == '*' {
            op1, ok := strconv.parse_int(p[1:])
            assert(ok)
            append(&actions, Action{kind=.Times, op1=op1})
        } else if p[0] == '/' {
            op1, ok := strconv.parse_int(p[1:])
            assert(ok)
            append(&actions, Action{kind=.Div, op1=op1})
        } else if p == "oct" {
            append(&actions, Action{kind=.Oct})
        } else if p == "bksp" {
            append(&actions, Action{kind=.Bksp})
        } else if strings.contains(p, "->") {
            ops := strings.split(p, "->")
            assert(len(ops) == 2)
            op1, ok1 := strconv.parse_int(ops[0])
            assert(ok1)
            op2, ok2 := strconv.parse_int(ops[1])
            assert(ok2)
            append(&actions, Action{kind=.Repl, op1=op1, op2=op2})
        } else {
            op1, ok := strconv.parse_int(p)
            assert(ok)
            append(&actions, Action{kind=.Val, op1=op1})
        }
    }

    if os.args[2] == "1" {
        fmt.println(solve(actions, 1))
    } else {
        fmt.println(solve(actions, 2))
    }
}
