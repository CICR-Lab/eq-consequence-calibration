function rates = expand_rates(hazus_idx, R)
% Expand each building's Hazus index (uint8/16; 0 = unmapped) into
% a 20-column casualty-rate vector.
% R is a 36x20 casualty-rate matrix aligned with hazusOrder.
    n = numel(hazus_idx);
    rates = nan(n, size(R,2));
    v = hazus_idx > 0;
    idx = double(hazus_idx(v));      % 1..36
    rates(v,:) = R(idx, :);
end
