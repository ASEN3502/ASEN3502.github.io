# Data for the finite difference error plot on the differentiation slide:
# error of the forward difference of f(x) = sin(x) at x = 1 as a function of
# the step size h.  Writes fd-error.csv, which fd-error-plot.tex plots.
#
#   julia fd-error.jl

using Printf

f(x) = sin(x)
x = 1.0
exact = cos(x)

open(joinpath(@__DIR__, "fd-error.csv"), "w") do io
    println(io, "h,err")
    for p in -16:0.125:0
        h = 10.0^p
        err = abs((f(x + h) - f(x))/h - exact)
        @printf(io, "%.6e,%.6e\n", h, max(err, 1e-20))
    end
end
