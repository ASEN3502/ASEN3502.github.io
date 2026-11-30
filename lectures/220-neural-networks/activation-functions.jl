# Renders activation-functions.png: six common activation functions.
#
#   julia activation-functions.jl     (needs Plots and LaTeXStrings in the default environment)

using Plots, LaTeXStrings

sigmoid(x) = 1 / (1 + exp(-x))
α = 0.1                                     # leaky relu slope for x < 0

fs = [
    ("sigmoid",    L"1/(1 + e^{-x})",      sigmoid),
    ("tanh",       L"\tanh(x)",            tanh),
    ("softplus",   L"\log(1 + e^{x})",     x -> log(1 + exp(x))),
    ("relu",       L"\max(0, x)",          x -> max(0, x)),
    ("leaky relu", L"\max(\alpha x, x)",   x -> max(α * x, x)),
    ("swish",      L"x\,\mathrm{sigmoid}(x)", x -> x * sigmoid(x)),
]

x = range(-2, 2, length=201)
ps = map(enumerate(fs)) do (i, (name, formula, f))
    plot(x, f.(x); title=name * "\n" * formula, titlefontsize=11, legend=false,
         lw=2, color="#123f63", xlims=(-2, 2), ylims=(-1, 2), framestyle=:box,
         xlabel=(i > 3 ? L"x" : ""), xformatter=(i > 3 ? :auto : _ -> ""),
         yformatter=(i % 3 == 1 ? :auto : _ -> ""))
end
plot(ps...; layout=(2, 3), size=(760, 470), dpi=200, margin=2Plots.mm)
savefig(joinpath(@__DIR__, "activation-functions.png"))
