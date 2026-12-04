# Zero curves and a Newton path for the systems example in
# nonlinear-equations.tex:
#     f1 = x1^2 + x2^2 - sin(x1 x2) - 4
#     f2 = x1 - x2 - cos(x1 x2)
# Neither equation can be solved explicitly for x1 or x2.
#
#   julia nonlinear-system.jl
using LinearAlgebra, Printf

function bisect(g, a, b)
    for _ in 1:60
        m = (a + b)/2
        g(a)*g(m) <= 0 ? (b = m) : (a = m)
    end
    return (a + b)/2
end

# f1 = 0 in polar coordinates: one r for each angle
open(joinpath(@__DIR__, "nonlinear-system-f1.csv"), "w") do io
    println(io, "x1,x2")
    for th in range(0, 2pi, length=241)
        r = bisect(r -> r^2 - 4 - sin(r^2*cos(th)*sin(th)), 1.0, 3.0)
        @printf(io, "%.4f,%.4f\n", r*cos(th), r*sin(th))
    end
end

# f2 = 0 in rotated coordinates s = x1 + x2, d = x1 - x2, where
# x1 x2 = (s^2 - d^2)/4: one d in [-1, 1] for each s
open(joinpath(@__DIR__, "nonlinear-system-f2.csv"), "w") do io
    println(io, "x1,x2")
    for s in range(-7, 7, length=281)
        d = bisect(d -> d - cos((s^2 - d^2)/4), -1.0, 1.0)
        @printf(io, "%.4f,%.4f\n", (s + d)/2, (s - d)/2)
    end
end

f(x) = [x[1]^2 + x[2]^2 - sin(x[1]*x[2]) - 4,
        x[1] - x[2] - cos(x[1]*x[2])]
J(x) = [2x[1] - x[2]*cos(x[1]*x[2])   2x[2] - x[1]*cos(x[1]*x[2]);
        1 + x[2]*sin(x[1]*x[2])       -1 + x[1]*sin(x[1]*x[2])]

open(joinpath(@__DIR__, "nonlinear-system-newton.csv"), "w") do io
    println(io, "x1,x2")
    x = [3.0, 3.0]
    for _ in 0:5
        @printf(io, "%.4f,%.4f\n", x...)
        x = x + J(x) \ (-f(x))
    end
end

# Optimization view: F(x) = sum of f_i(x)^2, zero exactly at the roots
F(x) = sum(abs2, f(x))
gradF(x) = 2*J(x)'*f(x)

# Contour lines of F by marching squares, written as separate line segments
# (blank line between segments)
open(joinpath(@__DIR__, "nonlinear-system-contours.csv"), "w") do io
    println(io, "x1,x2")
    g = range(-3.2, 3.7, length=140)
    V = [F([a, b]) for a in g, b in g]
    cross(p, q, vp, vq, c) = p .+ (c - vp)/(vq - vp) .* (q .- p)
    for c in (0.3, 1, 3, 8, 20, 50, 120), i in 1:length(g)-1, j in 1:length(g)-1
        P = ((g[i], g[j]), (g[i+1], g[j]), (g[i+1], g[j+1]), (g[i], g[j+1]))
        v = (V[i, j], V[i+1, j], V[i+1, j+1], V[i, j+1])
        pts = [cross(P[k], P[mod1(k+1, 4)], v[k], v[mod1(k+1, 4)], c)
               for k in 1:4 if (v[k] < c) != (v[mod1(k+1, 4)] < c)]
        for k in 1:2:length(pts)-1
            @printf(io, "%.3f,%.3f\n%.3f,%.3f\n\n", pts[k]..., pts[k+1]...)
        end
    end
end

# Newton's optimization method on F with backtracking line search, as on the
# equation sheet: solve H p = -grad F; fall back to steepest descent if p is
# not a descent direction; alpha_init = 1
function hessF(x)
    u = x[1]*x[2]
    H1 = [2 + x[2]^2*sin(u)       -cos(u) + u*sin(u);
          -cos(u) + u*sin(u)      2 + x[1]^2*sin(u)]
    H2 = [x[2]^2*cos(u)           sin(u) + u*cos(u);
          sin(u) + u*cos(u)       x[1]^2*cos(u)]
    fx = f(x)
    return 2*J(x)'*J(x) + 2*fx[1]*H1 + 2*fx[2]*H2
end

open(joinpath(@__DIR__, "nonlinear-system-newton-opt.csv"), "w") do io
    println(io, "x1,x2")
    x = [3.0, 3.0]
    for _ in 0:30
        @printf(io, "%.4f,%.4f\n", x...)
        g = gradF(x)
        norm(g) < 1e-8 && break
        p = -(hessF(x) \ g)
        dot(g, p) >= 0 && (p = -g)
        alpha = 1.0
        while F(x + alpha*p) > F(x) + 1e-4*alpha*dot(g, p)
            alpha /= 2
        end
        x = x + alpha*p
    end
end
