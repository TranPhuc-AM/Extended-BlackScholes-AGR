%% Information
% Version: 1.4.5
% Date   : 2026-12-21

%% Ham chinh
function [model] = BS_train(train, def)
% Tham so co dinh
dt     = def.dt;
P      = def.P;
alpha  = def.alpha;
lam    = def.lambda;
N      = def.N;
T      = def.T;

% Kiem tra dieu kien co ban
if mod(P, 2) ~= 0
    error('def.P nen la so chan de su dung antithetic variates.');
end
if numel(train) < T || N < T
    error('Kich thuoc train va N phai lon hon hoac bang def.T.');
end

% Tinh cac tham so can thiet
[a, ~, sigma, kappa] = fit_gbm(train, def);
e = exp(-lam * dt);

% Tao so gia doi ngau (antithetic)
Zh = randn(N - 1, P / 2);
Z  = [Zh, -Zh];

% Mo phong cac quy dao
X = zeros(N, P);
X(1, :) = log(train(1));
M = repmat(X(1), 1, P);

for k = 1:N-1
    Y = X(k, :) - M;
    X(k+1, :) = X(k, :) + (a - kappa * Y) * dt + sigma * sqrt(dt) * Z(k, :);
    M = e * M + (1 - e) * X(k+1, :);
end

paths = exp(X);
[slc_paths, slc_CEI] = selectPaths(train, paths, def);

tau     = 0.5 * (1-alpha) * log(P) * (log(P) - log(alpha));
denom   = median(slc_CEI);
if abs(denom) < eps
    denom = eps;
end
z       = (slc_CEI - min(slc_CEI)) / denom;
weight  = exp(-tau * z);
weights = weight(:).' / sum(weight); % hang 1 x K

model.slc_paths = slc_paths;
model.slc_CEI   = slc_CEI;
model.weights   = weights;
model.fit       = sum(slc_paths(1:T, :) .* weights, 2);
end

%% Ham phu
function [a, mu, sigma, kappa] = fit_gbm(train, def)
% Tham so co dinh
dt  = def.dt;
lam = def.lambda;

% Tinh ln S_t va M_t
x = log(train(:));
M = zeros(size(x));
M(1) = x(1);
e = exp(-lam * dt);

for k = 2:numel(x)
    M(k) = e * M(k-1) + (1 - e) * x(k);
end

% Uoc luong a, mu, sigma va kappa
Y = x - M;
r = diff(x) / dt;
p = polyfit(Y(1:end-1), r, 1); % r = a - kappa*Y => p(1) = -kappa, p(2) = a

kappa = -p(1);
a     = p(2);
sigma = std(diff(x)) / sqrt(dt);
mu    = a + 0.5 * sigma^2;
end

function [slc_paths, slc_CEI] = selectPaths(train, paths, def)
P     = def.P;
alpha = def.alpha;
T     = def.T;

train_T = train(1:T);
E    = train_T(:) - paths(1:T, :);
ME   = abs(mean(E, 1));
MAE  = mean(abs(E), 1);
RMSE = sqrt(mean(E.^2, 1));
CEI  = 0.15 * ME + 0.30 * MAE + 0.55 * RMSE;

K = max(1, min(P, round(P * alpha)));

[~, idx] = sort(CEI, 'ascend');

slc_paths = paths(:, idx(1:K));
slc_CEI   = CEI(idx(1:K));
end
