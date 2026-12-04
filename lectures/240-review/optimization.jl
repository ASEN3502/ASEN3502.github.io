# Data for the multidimensional optimization slide (optimization.tex):
# contour lines of Rosenbrock's function and the paths of gradient descent,
# Adam, and Newton's method (with Armijo backtracking) from (1.6, -0.6), a
# starting point where the three take visibly different routes.
#
#   julia optimization.jl
using LinearAlgebra, Printf

f(x) = (1 - x[1])^2 + 100*(x[2] - x[1]^2)^2
grad(x) = [-2*(1 - x[1]) - 400*x[1]*(x[2] - x[1]^2), 200*(x[2] - x[1]^2)]
hess(x) = [2 - 400*(x[2] - 3x[1]^2)   -400x[1];
           -400x[1]                   200.0]

csv(name, pts) = open(joinpath(@__DIR__, name), "w") do io
    println(io, "x1,x2")
    for p in pts
        @printf(io, "%.4f,%.4f\n", p...)
    end
end

# contour lines by marching squares, as separate segments (blank line between)
open(joinpath(@__DIR__, "opt-rosenbrock-contours.csv"), "w") do io
    println(io, "x1,x2")
    g1 = range(-2, 2, length=160); g2 = range(-1, 3, length=160)
    V = [f([a, b]) for a in g1, b in g2]
    cross(p, q, vp, vq, c) = p .+ (c - vp)/(vq - vp) .* (q .- p)
    for c in (0.3, 1, 3, 10, 30, 100, 300, 1000), i in 1:length(g1)-1, j in 1:length(g2)-1
        P = ((g1[i], g2[j]), (g1[i+1], g2[j]), (g1[i+1], g2[j+1]), (g1[i], g2[j+1]))
        v = (V[i, j], V[i+1, j], V[i+1, j+1], V[i, j+1])
        pts = [cross(P[k], P[mod1(k+1, 4)], v[k], v[mod1(k+1, 4)], c)
               for k in 1:4 if (v[k] < c) != (v[mod1(k+1, 4)] < c)]
        for k in 1:2:length(pts)-1
            @printf(io, "%.3f,%.3f\n%.3f,%.3f\n\n", pts[k]..., pts[k+1]...)
        end
    end
end

x0 = [1.6, -0.6]

# gradient descent, fixed step
let x = copy(x0), pts = [copy(x0)], alpha = 0.001, N = 2000
    for k in 1:N
        x = x - alpha*grad(x); push!(pts, copy(x))
    end
    csv("opt-path-gd.csv", pts[1:4:end])
    println("gradient descent, alpha = $alpha: $N iterations, x = ", x, " f = ", f(x))
end

# Adam
let x = copy(x0), pts = [copy(x0)], alpha = 0.2, gv = 0.9, gs = 0.999, N = 2000
    v = zeros(2); s = zeros(2)
    for k in 0:N-1
        g = grad(x)
        v = gv*v + (1 - gv)*g
        s = gs*s + (1 - gs)*(g .* g)
        vh = v/(1 - gv^(k + 1)); sh = s/(1 - gs^(k + 1))
        x = x - alpha ./ (1e-8 .+ sqrt.(sh)) .* vh
        push!(pts, copy(x))
    end
    csv("opt-path-adam.csv", pts[1:2:end])
    println("Adam, alpha = $alpha: $N iterations, x = ", x, " f = ", f(x))
end

# Newton's method with Armijo backtracking
let x = copy(x0), pts = [copy(x0)], k = 0
    while norm(grad(x)) > 1e-8
        g = grad(x)
        p = -(hess(x) \ g)
        dot(g, p) >= 0 && (p = -g)
        alpha = 1.0
        while f(x + alpha*p) > f(x) + 1e-4*alpha*dot(g, p)
            alpha /= 2
        end
        x = x + alpha*p; push!(pts, copy(x)); k += 1
    end
    csv("opt-path-newton.csv", pts)
    println("Newton with Armijo: $k iterations, x = ", x)
end
