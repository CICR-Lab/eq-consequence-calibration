clc
clear

script_dir = fileparts(mfilename("fullpath"));
data_dir = fullfile(script_dir, "data");
top_n_cities = 10;

S = load(fullfile(data_dir, "ghs_wup_city_accessibility_overlay.mat"), "city_access");
city_access = S.city_access;

Sevent = load(fullfile(data_dir, "gid1_accessibiity_results_withbase.mat"), ...
    "gid1_unacc_injury_60_post", ...
    "gid1_unacc_injury_60_base");

Srisk = load(fullfile(data_dir, "risk_gid0_gid1_acc_results.mat"), "GID1_sum");

event_nat_c_draw = sum(squeeze(Sevent.gid1_unacc_injury_60_post(1,:,:)), 1);
event_nat_u_draw = sum(squeeze(Sevent.gid1_unacc_injury_60_base(1,:,:)), 1);
event_nat_c = median(event_nat_c_draw, "omitnan");
event_nat_u = median(event_nat_u_draw, "omitnan");

event_city_c = sum(double(city_access.event60_cali(:)), "omitnan");
event_city_u = sum(double(city_access.event60_def(:)), "omitnan");
event_share_c = 100 * event_city_c / event_nat_c;
event_share_u = 100 * event_city_u / event_nat_u;

[~, ord_event_c] = sort(double(city_access.event60_cali(:)), "descend");
event_top3_names = string(city_access.names(ord_event_c(1:3)));

risk_nat_c_draw = sum(squeeze(Srisk.GID1_sum.UnaccInj60_post(1,:,:)), 1);
risk_nat_u_draw = sum(squeeze(Srisk.GID1_sum.UnaccInj60_base(1,:,:)), 1);
risk_nat_c = median(risk_nat_c_draw, "omitnan");
risk_nat_u = median(risk_nat_u_draw, "omitnan");

% Use draw-level city totals, then take the median, to avoid summing
% city-specific medians across polygons.
risk_city_c_draw = sum(double(city_access.risk60_cali_all), 1, "omitnan");
risk_city_u_draw = sum(double(city_access.risk60_def_all), 1, "omitnan");
risk_city_c = median(risk_city_c_draw, "omitnan");
risk_city_u = median(risk_city_u_draw, "omitnan");
risk_share_c = 100 * risk_city_c / risk_nat_c;
risk_share_u = 100 * risk_city_u / risk_nat_u;

risk_share_c_drawmedian = median(100 * (risk_city_c_draw ./ risk_nat_c_draw), "omitnan");
risk_share_u_drawmedian = median(100 * (risk_city_u_draw ./ risk_nat_u_draw), "omitnan");

top_def = top_n_mask_nonnegative(double(city_access.risk60_def_median(:)), top_n_cities);
top_cali = top_n_mask_nonnegative(double(city_access.risk60_cali_median(:)), top_n_cities);
entered = ~top_def & top_cali;
exited = top_def & ~top_cali;

fprintf("\n============================================================\n");
fprintf("GHS-WUP CITY OVERLAY ACCESSIBILITY SUMMARY\n");
fprintf("============================================================\n\n");

fprintf("Overlay metadata\n");
fprintf("  City polygons in overlay: %d\n", numel(city_access.names));
fprintf("  Cache version: %d\n", city_access.cache_version);
fprintf("  Risk investigation years stored in cache: %d\n\n", city_access.risk_investigation_years);

fprintf("2025 event | injured people with t_h > 1 h\n");
fprintf("  National total, unconstrained median: %.4f\n", event_nat_u);
fprintf("  National total, constrained median:   %.4f\n", event_nat_c);
fprintf("  City total, unconstrained:            %.4f\n", event_city_u);
fprintf("  City total, constrained:              %.4f\n", event_city_c);
fprintf("  City share, unconstrained:            %.4f%%\n", event_share_u);
fprintf("  City share, constrained:              %.4f%%\n", event_share_c);
fprintf("  Top 3 constrained cities:             %s, %s, %s\n\n", ...
    event_top3_names(1), event_top3_names(2), event_top3_names(3));

fprintf("Annual risk | injured people with t_h > 1 h\n");
fprintf("  National total, unconstrained median: %.4f people yr^-1\n", risk_nat_u);
fprintf("  National total, constrained median:   %.4f people yr^-1\n", risk_nat_c);
fprintf("  City total, unconstrained median:     %.4f people yr^-1\n", risk_city_u);
fprintf("  City total, constrained median:       %.4f people yr^-1\n", risk_city_c);
fprintf("  City share, unconstrained:            %.4f%%\n", risk_share_u);
fprintf("  City share, constrained:              %.4f%%\n", risk_share_c);
fprintf("  Audit: median of draw-level shares\n");
fprintf("    Unconstrained: %.4f%%\n", risk_share_u_drawmedian);
fprintf("    Constrained:   %.4f%%\n", risk_share_c_drawmedian);
fprintf("  Annual top-%d entries after calibration: %d\n", top_n_cities, nnz(entered));
fprintf("  Annual top-%d exits after calibration:   %d\n\n", top_n_cities, nnz(exited));

fprintf("Copy-ready text\n");
fprintf("  At the city-overlay scale, UN/GHSL-defined cities account for %.1f%% ", event_share_u);
fprintf("of event-level injured people with t_h > 1 h in the unconstrained estimates ");
fprintf("and %.1f%% in the constrained estimates; the largest constrained city-level ", event_share_c);
fprintf("access-delay counts occur in %s, %s and %s.\n", ...
    event_top3_names(1), event_top3_names(2), event_top3_names(3));
fprintf("  For annual risk, calibration changes the share of national hospital-access ");
fprintf("delays located in UN/GHSL-defined cities from %.1f%% to %.1f%%, and %d city ", ...
    risk_share_u, risk_share_c, nnz(entered));
fprintf("polygons newly enter the top %d of annual access-delay risk after calibration.\n\n", top_n_cities);

function mask = top_n_mask_nonnegative(values, n_top)
values = double(values(:));
valid = isfinite(values) & values >= 0;
mask = false(size(values));
if ~any(valid)
    return
end

n_keep = min(max(1, round(n_top)), nnz(valid));
[~, ord] = sort(values(valid), "descend");
idx_valid = find(valid);
mask(idx_valid(ord(1:n_keep))) = true;
end
