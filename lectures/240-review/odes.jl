# Data and numbers for the ODE slides (odes.tex).
#
#   julia odes.jl
#
# Writes ode-heun-*.csv and ode-adaptive-*.csv; the printed numbers are
# typed into odes.tex by hand.
using LinearAlgebra, Printf

csv(name, t, x) = open(joinpath(@__DIR__, name), "w") do io
    println(io, "t,x")
    for (a, b) in zip(t, x)
        @printf(io, "%.5f,%.5f\n", a, b)
    end
end

# ---- Chapra's example: xdot = 4 e^(0.8t) - 0.5x, x(0) = 2 -------------------
f(t, x) = 4exp(0.8t) - 0.5x
exact(t) = 4/1.3*(exp(0.8t) - exp(-0.5t)) + 2exp(-0.5t)

function phi(method, f, t, x, h)
    k1 = f(t, x)
    method == :euler    && return k1
    method == :heun     && return (k1 + f(t + h, x + k1*h))/2
    method == :midpoint && return f(t + h/2, x + k1*h/2)
    method == :ralston  && return k1/3 + 2/3*f(t + 3h/4, x + 3/4*k1*h)
    k2 = f(t + h/2, x + k1*h/2)
    k3 = f(t + h/2, x + k2*h/2)
    k4 = f(t + h, x + k3*h)
    return (k1 + 2k2 + 2k3 + k4)/6
end

function rk(method, f, t0, x0, h, N)
    t = [t0]; x = [x0]
    for i in 1:N
        push!(x, x[end] + phi(method, f, t[end], x[end], h)*h)
        push!(t, t[end] + h)
    end
    return t, x
end

println("one step, h = 1 (exact ", exact(1.0), ")")
for m in (:euler, :heun, :midpoint, :ralston, :rk4)
    println("  ", m, "  ", rk(m, f, 0.0, 2.0, 1.0, 1)[2][end])
end

println("Heun error at t = 2")
for h in (1.0, 0.5, 0.25)
    t, x = rk(:heun, f, 0.0, 2.0, h, round(Int, 2/h))
    h >= 0.5 && csv("ode-heun-$(h).csv", t, x)
    println("  h = ", h, "  x = ", x[end], "  error = ", abs(x[end] - exact(2.0)))
end

# ---- Adaptive step size: Chapra's pulse problem ----------------------------
g(t, x) = 10exp(-(t - 2)^2/(2*0.075^2)) - 0.6x

function euler_adaptive(f, t0, tf, x0, Es)
    t = [t0]; x = [x0]; h = (tf - t0)/100; nf = 0
    while t[end] < tf
        h = min(h, tf - t[end])
        k1 = f(t[end], x[end]); nf += 1
        xfull = x[end] + h*k1
        xmid = x[end] + h/2*k1
        xhalf = xmid + h/2*f(t[end] + h/2, xmid); nf += 1
        Ea = abs(xhalf - xfull)
        if Ea <= Es
            push!(t, t[end] + h); push!(x, xhalf)
        end
        h = 0.9h*sqrt(Es/max(Ea, 1e-16))
    end
    return t, x, nf
end

println("adaptive example, function evaluations")
for (name, N) in (("large", 20), ("small", 400))
    t, x = rk(:euler, g, 0.0, 0.5, 4/N, N)
    csv("ode-adaptive-$name.csv", t, x)
    println("  Euler h = ", 4/N, ": ", N)
end
t, x, nf = euler_adaptive(g, 0.0, 4.0, 0.5, 2e-3)
csv("ode-adaptive-adaptive.csv", t, x)
println("  adaptive Euler: ", nf, " (", length(t) - 1, " accepted steps)")
tr, xr = rk(:rk4, g, 0.0, 0.5, 0.001, 4000)
csv("ode-adaptive-reference.csv", tr[1:10:end], xr[1:10:end])
for (name, N) in (("large", 20), ("small", 400))
    println("  final error Euler ", name, ": ", abs(rk(:euler, g, 0.0, 0.5, 4/N, N)[2][end] - xr[end]))
end
println("  final error adaptive: ", abs(x[end] - xr[end]), "  max x ref ", maximum(xr))

# ---- BVP: Chapra's heated rod, T'' + h'(Tinf - T) = 0, T(0)=300, T(10)=400 --
hp = 0.05; Tinf = 200.0; L = 10.0; lam = sqrt(hp)
println("shooting: T = 200 + A e^(lam x) + B e^(-lam x), lam = ", lam)
TL(z0) = (A = (100 + z0/lam)/2; B = (100 - z0/lam)/2; (A, B, 200 + A*exp(lam*L) + B*exp(-lam*L)))
for z0 in (-5.0, -20.0)
    println("  z0 = ", z0, "  (A, B, T(L)) = ", TL(z0))
end
z = -5 + (-20 - -5)/(TL(-20.0)[3] - TL(-5.0)[3])*(400 - TL(-5.0)[3])
println("  secant z0 = ", z, "  (A, B, T(L)) = ", TL(z))

dx = 2.0; n = 4
A = SymTridiagonal(fill(2 + hp*dx^2, n), fill(-1.0, n - 1))
b = fill(hp*dx^2*Tinf, n); b[1] += 300; b[end] += 400
println("finite difference, dx = 2: diag ", 2 + hp*dx^2, " rhs ", b, " T = ", A\b)
