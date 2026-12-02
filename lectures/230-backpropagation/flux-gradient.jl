# Flux computes gradients automatically with backpropagation
# (reverse-mode automatic differentiation).
#
#   julia flux-gradient.jl     (needs Flux: julia -e 'using Pkg; Pkg.add("Flux")')

using Flux

# One input: f(x) = x^2 + 3x, so f'(x) = 2x + 3
f(x) = x^2 + 3x

# withgradient returns the value from the forward pass and the gradient from
# the backward pass. The gradient has one entry per argument of f.
y, grad = withgradient(f, 2.0)
@show y                             # 10.0
@show grad                          # (7.0,)


## Model from the lecture

# θ = [w, b]
m(x, θ) = tanh(θ[1]*x + θ[2])

l(x, y, θ) = (m(x, θ) - y)^2

# for the current datapoint
l(θ) = l(0.1, 0.4, θ)

y, grad = withgradient(l, [0.2, 0.3])
@show y
@show grad
