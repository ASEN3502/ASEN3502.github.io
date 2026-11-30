% Train a small neural network for regression with fitrnet
% (requires the Statistics and Machine Learning Toolbox)

x = linspace(-3, 3, 40)';                 % n-by-d inputs (one sample per row)
y = sin(2*x) + 0.1*randn(size(x));        % n-by-1 targets

% Solve the training optimization problem: minimize J(θ) over θ to get θ*
model = fitrnet(x, y, 'LayerSizes', [8 8], 'Activations', 'tanh', 'Verbose', 1, 'IterationLimit', 10000);

% Evaluate the model: ŷ = m(x; θ*)
xg = linspace(-3, 3, 200)';
yg = predict(model, xg);
yhat = predict(model, x);

plot(x, y, 'ko', xg, yg, 'LineWidth', 2)
xlabel('x'), ylabel('y'), legend('data', 'neural network')

rmse = sqrt(mean((y - yhat).^2))
