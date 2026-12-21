%% Information
% Version: 1.2.2
% Date   : 2026-12-21

%% Function
function [fc, CI] = BS_fc(model, def)
T     = def.T;
H     = def.H;
slc_paths = model.slc_paths;
weights = model.weights;

fc = sum(slc_paths(T+1:T+H, :).*weights, 2);

CI.no = (1:H)';
CI.fc = round(fc, 4);
q  = prctile(slc_paths(T+1:T+H, :), [2.5 97.5], 2);
CI.lo =  round(q(:,1), 4);
CI.up =  round(q(:,2), 4);

fc_paths = slc_paths(T+1:T+H, :);
CI.wlo = zeros(H,1);
CI.wup = zeros(H,1);

for k=1:H
    [x_sorted, idx] = sort(fc_paths(k,:), 'ascend');
    w_sorted = weights(idx);
    cw = cumsum(w_sorted);
    
    idx_lo = find(cw >= 0.025, 1, 'first'); % Vi tri phan tu dau tien cua cw >= 0.025 
    idx_up = find(cw >= 0.975, 1, 'first'); % Vi tri phan tu dau tien cua cw >= 0.975 

    CI.wlo(k) = round(x_sorted(idx_lo), 4);
    CI.wup(k) = round(x_sorted(idx_up), 4);
end

end

