# Data for the regression slides (regression.tex): noisy samples of a smooth
# function split into training and test sets, a cubic least-squares fit, and
# RMSE on both sets against polynomial order.
#
#   julia regression.jl
using LinearAlgebra, Random, Printf

Random.seed!(3502)
truth(x) = sin(1.5x) + 0.3x
xtrain = sort(4 .* rand(12)); ytrain = truth.(xtrain) .+ 0.2 .* randn(12)
xtest = sort(4 .* rand(8));   ytest = truth.(xtest) .+ 0.2 .* randn(8)

csv(name, header, cols...) = open(joinpath(@__DIR__, name), "w") do io
    println(io, header)
    for row in zip(cols...)
        println(io, join((@sprintf("%.5f", v) for v in row), ","))
    end
end
csv("regression-train.csv", "x,y", xtrain, ytrain)
csv("regression-test.csv", "x,y", xtest, ytest)

# polynomial regression of order m (centered and scaled x for conditioning)
Z(x, m) = [((xi - 2)/2)^j for xi in x, j in 0:m]
fit(m) = Z(xtrain, m) \ ytrain
rmse(a, x, y) = sqrt(sum(abs2, Z(x, length(a) - 1)*a - y)/length(y))

xs = range(0, 4, length=201)
csv("regression-fit.csv", "x,cubic,order9", xs, Z(xs, 3)*fit(3), Z(xs, 9)*fit(9))
orders = 0:9
csv("regression-rmse.csv", "order,train,test", orders,
    [rmse(fit(m), xtrain, ytrain) for m in orders],
    [rmse(fit(m), xtest, ytest) for m in orders])
for m in orders
    @printf("order %d: RMSE train %.3f  test %.3f\n", m, rmse(fit(m), xtrain, ytrain), rmse(fit(m), xtest, ytest))
end
