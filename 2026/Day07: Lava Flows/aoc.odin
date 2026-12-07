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
        equations := make([dynamic]Equation)
        for c in cons {
            vec0, ok0 := items[c.op0]
            vec1, ok1 := items[c.op1]
            vec2, ok2 := c.vec2, c.ok2
            if c.kind == .Between {
                vec2, ok2 = items[c.op2]
            }

            eq := make(Equation)
            if c.kind == .Between {
                if ok0 { eq = expr_add(eq, vec_mult(vec0, 2)) }
                else { eq = expr_add(eq, Var{2, c.op0}) }

            } else {
                if ok0 { eq = expr_add(eq, vec0) }
                else { eq = expr_add(eq, Var{1, c.op0}) }
            }

            if ok1 { eq = expr_add(eq, vec_mult(vec1, -1)) }
            else { eq = expr_add(eq, Var{-1, c.op1}) }

            if ok2 { eq = expr_add(eq, vec_mult(vec2, -1)) }
            else { eq = expr_add(eq, Var{-1, c.op2}) }

            append(&equations, eq)
            eq_pprint(eq)
        }
        fmt.println("-----------------")

        target = "X"
        assert(len(cons) != 0)
        // for {
            // Update known terms
            // for &c in cons {
            //     c.vec0, c.ok0 = items[c.op0]
            //     c.vec1, c.ok1 = items[c.op1]
            //     vec2, ok2 := items[c.op2]
            //     if c.kind == .Between { c.vec2, c.ok2 = vec2, ok2 }
            // }

            // new_cons := make([dynamic]Cons)
            // for c1 in cons {
            //     if c1.ok0 && c1.ok1 && c1.ok2 { continue }
            //
            //     if c1.kind == .From {
            //         append(&new_cons, c1)
            //         continue
            //     }
            //     // if !c1.ok0 && !c1.ok1 && !c1.ok2 {
            //     //     append(&new_cons, c1)
            //     //     continue
            //     // }
            //     for c2 in cons {
            //         if c1 == c2 { continue }
            //         pprint_cons(c1)
            //         pprint_cons(c2)
            //         found := solve(&items, c1, c2)
            //         fmt.println("----")
            //         if !found {
            //             append(&new_cons, c1)
            //             break
            //         }
            //     }
            // }
            // fmt.println(len(cons), len(new_cons))
            // if len(cons) == len(new_cons) { break }
            // cons = new_cons

            // break
        // }
        for c in cons {
            count := 0
            if c.ok0 { count += 1 }
            if c.ok1 { count += 1 }
            if c.ok2 { count += 1 }
            if count >= 1 { pprint_cons(c) }
        }
        // for c in cons {
        //     pprint_cons(c)
        // }
        fmt.println("-----")
        for k, v in items {
            fmt.println(k, "->", vec_str(v))
        }
    }
    vec, ok := items[target]
    // assert(ok)
    fmt.printf("%v,%v\n", vec.x, vec.y)
}




Var :: struct {
    c: int,
    var: string,
}

Expr :: union { Var, Vec2D }

Equation :: [dynamic]Expr

expr_add :: proc(eq: Equation, curr: Expr) -> Equation {
    result := make(Equation)
    vec1, is_vec1 := curr.(Vec2D)
    var1, is_var1 := curr.(Var)
    zero := Vec2D{}
    done := (is_vec1 && vec1 == zero)
    for e in eq {
        if done { append(&result, e); continue }
        vec2, is_vec2 := e.(Vec2D)
        var2, is_var2 := e.(Var)

        if is_vec1 && is_vec2 {
            vec3 := vec_trans(vec1, vec2, 1)
            done = true
            if vec3 == zero { continue }
            append(&result, vec3)
            continue

        } else if is_var1 && is_var2 && var1.var == var2.var {
            var3 := Var{var1.c + var2.c, var1.var}
            done = true
            if var3.c == 0 { continue }
            append(&result, var3)
            continue
        }
        append(&result, e)
    }
    if !done { append(&result, curr) }
    return result
}




to_expr :: proc(c: Cons, f: int) -> [dynamic]Expr {
    result := make([dynamic]Expr)

    if c.kind == .Between {
        if c.ok0 { result = expr_add(result, vec_mult(c.vec0, 2 * f)) }
        else { result = expr_add(result, Var{2 * f, c.op0}) }

    } else {
        if c.ok0 { result = expr_add(result, vec_mult(c.vec0, f)) }
        else { result = expr_add(result, Var{f, c.op0}) }
    }

    if c.ok1 { result = expr_add(result, vec_mult(c.vec1, -1 * f)) }
    else { result = expr_add(result, Var{-1 * f, c.op1}) }

    if c.ok2 { result = expr_add(result, vec_mult(c.vec2, -1 * f)) }
    else { result = expr_add(result, Var{-1 * f, c.op2}) }

    return result
}


solve :: proc(items: ^map[string]Vec2D, c1, c2: Cons) -> bool {
    e1 := to_expr(c1, 1)
    fmt.println(">>>>", e1)

    found := false
    for f in -2..=-1 {
        fmt.println(f)
        e2 := to_expr(c2, f)
        fmt.println(">>>>", e2)
        e3 := make([dynamic]Expr)
        for term in e1 { append(&e3, term) }
        for term in e2 {
            e3 = expr_add(e3, term)
        }
        fmt.println("????", e3)
        if len(e3) == 2 {
            vec1, is_vec1 := e3[0].(Vec2D)
            var1, is_var1 := e3[0].(Var)
            vec2, is_vec2 := e3[1].(Vec2D)
            var2, is_var2 := e3[1].(Var)
            if is_vec1 && is_vec2 { continue }
            else if is_var1 && is_var2 { continue }
            var, vec := sort_them(vec1, vec2, var1, var2, is_vec1, is_var1, is_vec2, is_var2)
            items[var.var] = vec_div(vec, -1 * var.c)
            fmt.println("FOUND!", var.var, items[var.var])
            found = true
        }
    }
    return found
}

sort_them :: proc(vec1, vec2: Vec2D, var1, var2: Var, is_vec1, is_var1, is_vec2, is_var2: bool) -> (Var, Vec2D) {
    if is_var1 { return var1, vec2 }
    return var2, vec1
}

vec_trans :: proc(a, b: Vec2D, op:int) -> Vec2D {
    return Vec2D{x = a.x + op * b.x, y = a.y + op * b.y}
}

vec_mult :: proc(a: Vec2D, op:int) -> Vec2D {
    return Vec2D{x = op * a.x, y = op * a.y}
}

vec_div :: proc(a: Vec2D, op:int) -> Vec2D {
    return Vec2D{x = a.x / op, y = a.y / op}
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


eq_pprint :: proc(eq: Equation) {
    vars := make([dynamic]string)
    for e in eq {
        vec, is_vec := e.(Vec2D)
        var, is_var := e.(Var)
        if is_vec {
            fmt.printf("-(%v,%v) ", vec.x, vec.y)
        } else {
            append(&vars, var.var)
            if var.c == -1 { fmt.print("-") }
            else if var.c != 1 { fmt.printf("%v*", var.c) }
            fmt.printf("\x1b[33m%v\x1b[0m ", var.var)
        }
    }
    fmt.println()
    fmt.println(vars)
}
