%% Information
% Version: 1.2.4
% Date   : 2026-12-21

function [train, fit, test, fc, h1, CI] = forecast()
close;
rng(123);

def.H    = 60; % So thoi ky can du bao

S = flip(readmatrix(fullfile('..', 'data', 'data2.csv')));

def.N       = numel(S)+def.H;
def.dt      = 1/def.N;

def.P       = 35000;
def.alpha   = 0.01;
def.lambda  = 10;

def.T    = def.N - def.H;

train = S;
test = zeros(def.H,1);

[model] = BS_train(train, def);
fit = model.fit;

[fc, CI] = BS_fc(model, def);

figure(1)

hold on

h1 = fill([def.T+1:def.N fliplr(def.T+1:def.N)], ...
     [CI.up' fliplr(CI.lo')], ...
     [0.5, 0.5, 0.7], ...
     'EdgeColor', 'none', ...
     'FaceAlpha', 0.4);
 
fill([def.T+1:def.N fliplr(def.T+1:def.N)], ...
     [CI.wup' fliplr(CI.wlo')], ...
     [0.7, 0.5, 0.5], ...
     'EdgeColor', 'none', ...
     'FaceAlpha', 0.4);
 
plot(1:def.T, S, '-b', 'LineWidth' , 1);
plot(1:def.T, fit, 'r', 'LineWidth',1)
plot(def.T+1:def.N, fc, '--g', 'LineWidth',2)
 
hold off
legend('Unweighted 95% Forecast Interval',...
    'Weighted 95% Forecast Interval',...
    'Actual', 'Fitted', 'Forecast', ...
    'Location', 'best');
xlabel('Time');
ylabel('Stock price');
grid on;

end
