# Data for the conditioning / roundoff plot on the linear systems slide.
# Reproduces Lab 1, Tasks 3.5-3.6: two masses, three springs (k, K, k), force
# F on mass 1.  Writes cond-roundoff.csv, which review.tex plots with pgfplots.
#
#   julia cond-roundoff.jl

using LinearAlgebra, Printf

# Inverse via LU factorization without pivoting, as in Lab 1's lu_inv.
function lu_inv(A::Matrix{T}) where T
    n = size(A, 1)
    U = copy(A)
    L = Matrix{T}(I, n, n)
    for c in 1:n-1, r in c+1:n
        f = U[r, c] / U[c, c]
        L[r, c] = f
        U[r, c:n] .-= f .* U[c, c:n]
    end
    Ainv = zeros(T, n, n)
    for k in 1:n
        e = zeros(T, n); e[k] = one(T)
        d = zeros(T, n); x = zeros(T, n)
        for r in 1:n
            d[r] = e[r] - sum(L[r, 1:r-1] .* d[1:r-1]; init=zero(T))
        end
        for r in n:-1:1
            x[r] = (d[r] - sum(U[r, r+1:n] .* x[r+1:n]; init=zero(T))) / U[r, r]
        end
        Ainv[:, k] = x
    end
    return Ainv
end

# |T_mat - T_inf| / |T_inf|, with T_mat = K (u2 - u1) and T_inf = -F/2
function tension_error(A, b, K)
    u = lu_inv(A) * b
    return abs(K * (u[2] - u[1]) + 0.5) / 0.5
end

k = 0.01
F = 1.0
open(joinpath(@__DIR__, "cond-roundoff.csv"), "w") do io
    println(io, "K,cond,double,single")
    for K in 10 .^ (0:0.25:14)
        A = [k+K -K; -K K+k]
        b = [F, 0.0]
        c = opnorm(A) * opnorm(lu_inv(A))
        ed = tension_error(A, b, K)
        es = tension_error(Float32.(A), Float32.(b), Float32(K))
        @printf(io, "%.6e,%.6e,%.6e,%s\n", K, c, ed, isfinite(es) ? @sprintf("%.6e", es) : "nan")
    end
end
