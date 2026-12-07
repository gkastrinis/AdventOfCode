package main

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:os"
import "core:slice"
import "core:sort"

Vec2D :: struct {
    x: int,
    y: int
}

Kind :: enum { From, Between }

Cons :: struct {
    kind: Kind,
    op0: string,
    op1: string,
    op2: string,

    vec0: Vec2D,
    vec1: Vec2D,
    vec2: Vec2D,

    ok0: bool,
    ok1: bool,
    ok2: bool,
}

main :: proc() {
    data, err := os.read_entire_file(os.args[1], context.allocator)
    if err != nil {
        fmt.println("Error", err)
        return
    }

    cons := make([dynamic]Cons)
    items := make(map[string]Vec2D)
    lines := strings.split_lines(string(data))
    for line in lines {
        if line == "" { continue }
        parts := strings.fields(line)
        sz := len(parts)
        if sz == 4 {
            coords := strings.split(parts[3], ",")
            x, ok1 := strconv.parse_int(coords[0])
            y, ok2 := strconv.parse_int(coords[1])
            assert(ok1 && ok2)
            items[parts[0]] = Vec2D{x=x, y=y}
        } else if sz == 5 {
            coords := strings.split(parts[2], ",")
            x, ok1 := strconv.parse_int(coords[0])
            y, ok2 := strconv.parse_int(coords[1])
            assert(ok1 && ok2)
            vec := Vec2D{x=x, y=y}
            append(&cons, Cons{kind=.From, op0=parts[0], op1=parts[4], vec2=vec, ok2=true})
        } else if sz == 6 {
            append(&cons, Cons{kind=.Between, op0=parts[0], op1=parts[3], op2=parts[5]})
        }
    }
    for len(cons) > 0 {
        new_cons := make([dynamic]Cons)
        for c in cons {
            #partial switch c.kind {
            case .From:
                p0, ok0 := items[c.op0]
                p1, ok1 := items[c.op1]
                if ok1 {
                    items[c.op0] = vec_trans(p1, c.vec2, 1)
                } else {
                    if ok0 {
                        items[c.op1] = vec_trans(p0, c.vec2, -1)
                    } else {
                        append(&new_cons, c)
                    }
                }
            case .Between:
                p0, ok0 := items[c.op0]
                p1, ok1 := items[c.op1]
                p2, ok2 := items[c.op2]
                if ok1 && ok2 {
                    items[c.op0] = vec_mid(p1, p2)
                } else if ok1 && ok0 {
                    items[c.op2] = vec_mid_rev(p0, p1)
                } else if ok2 && ok0 {
                    items[c.op1] = vec_mid_rev(p0, p2)
                } else {
                    append(&new_cons, c)
                }
            }
        }
        if len(cons) == len(new_cons) { break }
        cons = new_cons
    }

    target: string
    if os.args[2] == "1" {
        target = "SHOVEL"
    } else {
        target = "X"
        assert(len(cons) != 0)
        for {
            // Update known terms
            for &c in cons {
                c.vec0, c.ok0 = items[c.op0]
                c.vec1, c.ok1 = items[c.op1]
                vec2, ok2 := items[c.op2]
                if c.kind == .Between { c.vec2, c.ok2 = vec2, ok2 }
            }

            new_cons := make([dynamic]Cons)
            for c1 in cons {
                if c1.kind == .From {
                    append(&new_cons, c1)
                    continue
                }
                // if !c1.ok0 && !c1.ok1 && !c1.ok2 {
                //     append(&new_cons, c1)
                //     continue
                // }
                for c2 in cons {
                    if c1 == c2 { continue }
                    pprint_cons(c1)
                    pprint_cons(c2)
                    // if c2.kind == .From { continue }
                    // if c1 == c2 || c1.op0 != c2.op0 { continue }
                    // if !c2.ok0 && !c2.ok1 && !c2.ok2 { continue }
                    op, vec := cons_sub(c1, c2)
                    fmt.println("----")
                    if op == "" {
                        append(&new_cons, c1)
                        break
                    }
                    items[op] = vec
                    fmt.println("found", op, vec)
                }
            }
            fmt.println(len(cons), len(new_cons))
            if len(cons) == len(new_cons) { break }
            cons = new_cons
        }
        // for c in cons {
            // pprint_cons(c)
        // }
    }
    vec, ok := items[target]
    // assert(ok)
    fmt.printf("%v,%v\n", vec.x, vec.y)
}

Expr :: union { string, Vec2D }

foo :: proc(c: Cons) -> [dynamic]Expr {
    result := make([dynamic]Expr)
    append(&result, Vec2D{})

    return result
}

cons_sub :: proc(c1, c2: Cons) -> (string, Vec2D) {
    result := foo(c1)
    fmt.println(">>>>", result)



    xs, ys := terms(c1, "x"), terms(c2, "y")
    merged := make([dynamic]string)
    defer delete(merged)
    append(&merged, ..xs[:])
    append(&merged, ..ys[:])
    sort.quick_sort(merged[:])
    unique := make([dynamic]string)
    defer delete(unique)
    i := 0
    for i < len(merged)-1 {
        if merged[i] != merged[i+1] {
            append(&unique, merged[i])
            i += 1
            continue
        }
        i += 2
    }
    if c2.kind == .From {
    pprint_cons(c1)
    pprint_cons(c2)
    fmt.println(unique)
    }
    if len(unique) == 2 {
        a, b: string
        if unique[0][1] == '_' {
            a, b = unique[1], unique[0]
        } else if unique[1][1] == '_' {
            a, b = unique[0], unique[1]
        } else {
            return "", Vec2D{}
        }
        assert(a[0] == '-')
        // assert(a[1] != '_')
        if a[1] == '_' { return "", Vec2D{} }
        cons: Cons
        if b[2] == 'x' {
            cons = c1
        } else if b[2] == 'y' {
            cons = c2
        }
        vec: Vec2D
        if b[4] == '0' {
            vec = cons.vec0
        } else if b[4] == '1' {
            vec = cons.vec1
        } else {
            vec = cons.vec2
        }
        // fmt.println(a[1:], vec)
        return a[1:], vec
    }
    return "", Vec2D{}
}

terms :: proc(c: Cons, tag: string) -> [3]string {
    x0, x1, x2: string
    if c.ok0 { x0 = fmt.tprintf("2_%v_0", tag) }
    else { x0 = fmt.tprintf("2%v", c.op0) }
    if c.kind == .Between {
        if c.ok1 { x1 = fmt.tprintf("-_%v_1", tag) }
        else { x1 = fmt.tprintf("-%v", c.op1) }
        if c.ok2 { x2 = fmt.tprintf("-_%v_2", tag) }
        else { x2 = fmt.tprintf("-%v", c.op2) }
    } else {
        if c.ok1 { x1 = fmt.tprintf("-2_%v_1", tag) }
        else { x1 = fmt.tprintf("-2%v", c.op1) }
        if c.ok2 { x2 = fmt.tprintf("-2_%v_2", tag) }
        else { x2 = fmt.tprintf("-2%v", c.op2) }
    }
    return [3]string{x0, x1, x2}
}


vec_trans :: proc(a, b: Vec2D, op:int) -> Vec2D {
    return Vec2D{x = a.x + op * b.x, y = a.y + op * b.y}
}

vec_mult :: proc(a: Vec2D, op:int) -> Vec2D {
    return Vec2D{x = op * a.x, y = op * a.y}
}

vec_mid :: proc(a, b: Vec2D) -> Vec2D {
    return Vec2D{x = (a.x + b.x)/2, y = (a.y + b.y)/2}
}

vec_mid_rev :: proc(a, b: Vec2D) -> Vec2D {
    return Vec2D{x = b.x * 2 - a.x, y = b.y * 2 - a.y}
}

vec_str :: proc(vec: Vec2D) -> string {
    return fmt.tprintf("(%d,%d)", vec.x, vec.y)
}

pprint_cons :: proc(c: Cons) {
    #partial switch c.kind {
    case .From:
        if c.ok0 { fmt.printf("%v - ", vec_str(c.vec0)) }
        else { fmt.printf("\x1b[31m%v\x1b[0m - ", c.op0) }

        if c.ok1 { fmt.printf("%v - ", vec_str(c.vec1)) }
        else { fmt.printf("\x1b[31m%v\x1b[0m - ", c.op1) }
        fmt.println(vec_str(c.vec2))
    case .Between:
        if c.ok0 { fmt.printf("2 * %v - ", vec_str(c.vec0)) }
        else { fmt.printf("2 * \x1b[31m%v\x1b[0m - ", c.op0) }

        if c.ok1 { fmt.printf("%v - ", vec_str(c.vec1)) }
        else { fmt.printf("\x1b[31m%v\x1b[0m - ", c.op1) }

        if c.ok2 { fmt.printf("%v\n", vec_str(c.vec2)) }
        else { fmt.printf("\x1b[31m%v\x1b[0m\n", c.op2) }
    }
}
