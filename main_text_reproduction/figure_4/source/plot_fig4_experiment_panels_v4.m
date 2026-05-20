script_dir = fileparts(mfilename("fullpath"));
figure4_dir = fileparts(script_dir);
data_dir = fullfile(figure4_dir, "data");
lookup_file = fullfile(data_dir, "ghs_wup_building_lookup.mat");
city_share_root = fullfile(data_dir, "cityshare");
emt_cache_dir = fullfile(data_dir, "emt_main");

two_stage_root = data_dir;
city_root = data_dir;
L = load(lookup_file, "lookup");
lookup = L.lookup;

Sb = load(fullfile(two_stage_root, "building", "building_two_stage_results.mat"), "results");
Sr = load(fullfile(two_stage_root, "road_main", "road_two_stage_main_results.mat"), "results");
Se = load(fullfile(two_stage_root, "emt_main", "emt_two_stage_main_results.mat"), "results");
Sbc = load(fullfile(city_root, "building_cityscale_rep_results.mat"), "results");
Src = load(fullfile(city_root, "road_main", "road_main_cityscale_rep_results.mat"), "results");
Sec = load(fullfile(city_root, "emt_main", "emt_main_cityscale_rep_results.mat"), "results");

Rb = Sb.results;
Rr = Sr.results;
Re = Se.results;
Rbc = Sbc.results;
Rrc = Src.results;
Rec = Sec.results;

b_idx = find(strcmpi(string({Rb.scenario_results.scenario_name}), "MCF_DUM"), 1, "first");
if isempty(b_idx)
    error('Could not find building scenario MCF_DUM.');
end
Mb = Rb.scenario_results(b_idx).metric_results.AAF;
Mbc = Rbc.scenario_results(b_idx).metric_results.AAF;

rep_k_fig = min(10, max(Re.k_list));
C = get_region_palette();
pop_ord_all = sort_top_ord(Rbc.uc_pop_2025, numel(Rbc.uc_pop_2025));
city_build_rel_def = 100 * mean(double(Mbc.uc_rel_red_def), 2, "omitnan");
city_build_rel_cali = 100 * mean(double(Mbc.uc_rel_red_cali), 2, "omitnan");
city_road_rel_def = 100 * mean(double(Rrc.rel_red_def_uc), 2, "omitnan");
city_road_rel_cali = 100 * mean(double(Rrc.rel_red_cali_uc), 2, "omitnan");
[city_emt_rel_def, city_emt_rel_cali, emt_city_note] = load_or_compute_emt_city_relative_at_k(emt_cache_dir, Re, Rec, rep_k_fig);
if strlength(emt_city_note) > 0
    warning('%s', char(emt_city_note));
end
share_build = compute_city_share_pair( ...
    sum(double(Mbc.uc_gain_def), 1), sum(double(Mbc.uc_gain_cali), 1), ...
    double(Mb.national_red_def(:, Mb.rep_idx))', double(Mb.national_red_cali(:, Mb.rep_idx))');
share_road = compute_city_share_pair( ...
    sum(double(Rrc.red_def_uc), 1), sum(double(Rrc.red_cali_uc), 1), ...
    double(Rr.national_red60_def(:, Rr.rep_idx))', double(Rr.national_red60_cali(:, Rr.rep_idx))');
share_emt = load_or_extract_emt_share_at_k(city_share_root, Rec, Re, rep_k_fig);

% 1. Building national: two-stage only
fig = figure('Color', 'w', 'Position', [80 80 820 540], 'Name', 'Fig4_1_Building_National_Compare');
ax = axes(fig); hold(ax, 'on');
plot(ax, Mb.budget_pct, 100 * mean(Mb.national_rel_red_def, 1, "omitnan"), '--', 'Color', [0.22 0.49 0.78], 'LineWidth', 2.0);
plot(ax, Mb.budget_pct, 100 * mean(Mb.national_rel_red_cali, 1, "omitnan"), '-', 'Color', [0.05 0.28 0.55], 'LineWidth', 2.4);
xline(ax, Mb.rep_budget_pct, '--', 'Color', [0.55 0.55 0.55], 'LineWidth', 1.2);
format_curve_axes(ax, true, 'National retrofit budget (% of national URM floor area)', ...
    'Relative reduction in AAF (%)', 'Building retrofit | national');
legend(ax, {'Unconstrained', 'Constrained'}, ...
    'Location', 'best', 'Box', 'off');

plot_city_share_inset( ...
    'Fig4_1a_Building_CityShareInset', [920 80 360 235], share_build, ...
    sprintf('Building city share of total reduction (%.1f%% budget)', Mb.rep_budget_pct));

% 2. Road national: two-stage only
fig = figure('Color', 'w', 'Position', [90 90 820 540], 'Name', 'Fig4_2_Road_National_Compare');
ax = axes(fig); hold(ax, 'on');
plot(ax, Rr.budget_pct, 100 * mean(Rr.national_rel_red60_def, 1, "omitnan"), '--', 'Color', [0.22 0.49 0.78], 'LineWidth', 2.0);
plot(ax, Rr.budget_pct, 100 * mean(Rr.national_rel_red60_cali, 1, "omitnan"), '-', 'Color', [0.05 0.28 0.55], 'LineWidth', 2.4);
xline(ax, Rr.rep_budget_pct, '--', 'Color', [0.55 0.55 0.55], 'LineWidth', 1.2);
format_curve_axes(ax, true, 'National reopening budget (% of national disrupted road length)', ...
    'Relative reduction in injured people with t_h > 60 min (%)', 'Road reopening | national');
legend(ax, {'Unconstrained', 'Constrained'}, ...
    'Location', 'best', 'Box', 'off');

plot_city_share_inset( ...
    'Fig4_2a_Road_CityShareInset', [930 90 360 235], share_road, ...
    sprintf('Road city share of total reduction (%.1f%% budget)', Rr.rep_budget_pct));

% 3. EMT national: two-stage only
fig = figure('Color', 'w', 'Position', [100 100 820 540], 'Name', 'Fig4_3_EMT_National_Compare');
ax = axes(fig); hold(ax, 'on');
plot(ax, Re.k_list, 100 * mean(Re.national_rel_red60_def, 1, "omitnan"), '--', 'Color', [0.22 0.49 0.78], 'LineWidth', 2.0);
plot(ax, Re.k_list, 100 * mean(Re.national_rel_red60_cali, 1, "omitnan"), '-', 'Color', [0.05 0.28 0.55], 'LineWidth', 2.4);
xline(ax, rep_k_fig, '--', 'Color', [0.55 0.55 0.55], 'LineWidth', 1.2);
format_curve_axes(ax, false, 'National EMT deployment budget (sites)', ...
    'Relative reduction in injured people with t_h > 60 min (%)', 'EMT siting | national');
legend(ax, {'Unconstrained', 'Constrained'}, ...
    'Location', 'best', 'Box', 'off');

plot_city_share_inset( ...
    'Fig4_3a_EMT_CityShareInset', [940 100 360 235], share_emt, ...
    sprintf('EMT city share of total reduction (%d-site setting)', int32(rep_k_fig)));

% 4. Building top 3 regions
fig = figure('Color', 'w', 'Position', [110 110 860 560], 'Name', 'Fig4_4_Building_Regions');
ax = axes(fig); hold(ax, 'on');
plot_region_pair_curves(ax, Mb.budget_pct, 100 * Mb.region_rel_red_def, 100 * Mb.region_rel_red_cali, ...
    Mb.region_ids, Rb.report_region_ids, Rb.report_region_names, Mb.rep_budget_pct, true, C);
format_curve_axes(ax, true, 'National retrofit budget (% of national URM floor area)', ...
    'Relative reduction in AAF (%)', 'Building retrofit | top 3 regions');

% 5. Road top 3 regions
fig = figure('Color', 'w', 'Position', [120 120 860 560], 'Name', 'Fig4_5_Road_Regions');
ax = axes(fig); hold(ax, 'on');
plot_region_pair_curves(ax, Rr.budget_pct, 100 * Rr.region_rel_red60_def, 100 * Rr.region_rel_red60_cali, ...
    Rr.region_ids, Rr.report_region_ids, Rr.report_region_names, Rr.rep_budget_pct, true, C);
format_curve_axes(ax, true, 'National reopening budget (% of national disrupted road length)', ...
    'Relative reduction in injured people with t_h > 60 min (%)', 'Road reopening | top 3 regions');

% 6. EMT top 3 regions
fig = figure('Color', 'w', 'Position', [130 130 860 560], 'Name', 'Fig4_6_EMT_Regions');
ax = axes(fig); hold(ax, 'on');
plot_region_pair_curves(ax, Re.k_list, 100 * Re.region_rel_red60_def, 100 * Re.region_rel_red60_cali, ...
    Re.region_ids, Re.report_region_ids, Re.report_region_names, rep_k_fig, false, C);
format_curve_axes(ax, false, 'National EMT deployment budget (sites)', ...
    'Relative reduction in injured people with t_h > 60 min (%)', 'EMT siting | top 3 regions');

% 7-9. All cities ordered by population
plot_city_benefit_population_order_panel( ...
    'Fig4_7_Building_City_AllByPopulation', [140 140 900 560], ...
    city_build_rel_cali, city_build_rel_def, ...
    pop_ord_all, ...
    [], ...
    'Additional AAF reduction (percentage points)', ...
    'Building city-level benefit | urban centres ordered by population');

plot_city_benefit_population_order_panel( ...
    'Fig4_8_Road_City_AllByPopulation', [150 150 900 560], ...
    city_road_rel_cali, city_road_rel_def, ...
    pop_ord_all, ...
    [], ...
    'Additional reduction in injured people with t_h > 60 min (percentage points)', ...
    'Road city-level benefit | urban centres ordered by population');

plot_city_benefit_population_order_panel( ...
    'Fig4_9_EMT_City_AllByPopulation', [160 160 900 560], ...
    city_emt_rel_cali, city_emt_rel_def, ...
    pop_ord_all, ...
    [], ...
    'Additional reduction in injured people with t_h > 60 min (percentage points)', ...
    'EMT city-level benefit | urban centres ordered by population');

fprintf('\nOpened Fig. 4 experiment panels v4 (1-9 plus 3 city-share inset windows).\n');

function [city_rel_def, city_rel_cali, note] = load_or_compute_emt_city_relative_at_k(cache_dir, Re, Rec, rep_k_fig)
note = "";
cache_file = fullfile(cache_dir, sprintf("emt_main_cityscale_plot_k%d.mat", int32(rep_k_fig)));

if isfile(cache_file)
    S = load(cache_file, "cache");
    city_rel_def = double(S.cache.city_rel_def);
    city_rel_cali = double(S.cache.city_rel_cali);
    return
end

if isfield(Rec, "rep_k") && double(Rec.rep_k) == rep_k_fig
    city_rel_def = 100 * mean(double(Rec.rel_red_def_uc), 2, "omitnan");
    city_rel_cali = 100 * mean(double(Rec.rel_red_cali_uc), 2, "omitnan");
    return
end

city_rel_def = 100 * mean(double(Rec.rel_red_def_uc), 2, "omitnan");
city_rel_cali = 100 * mean(double(Rec.rel_red_cali_uc), 2, "omitnan");
if isfield(Rec, "rep_k")
    note = sprintf('Could not find EMT city cache at %d sites. Falling back to saved rep_k=%d results for panel f.', ...
        int32(rep_k_fig), int32(Rec.rep_k));
else
    note = sprintf('Could not find EMT city cache at %d sites. Falling back to saved EMT city-scale results.', ...
        int32(rep_k_fig));
end
end

function out = load_or_extract_emt_share_at_k(city_share_root, Rec, Re, rep_k_fig)
curve_file = fullfile(city_share_root, "emt_main_cityshare_curve_results.mat");
if isfile(curve_file)
    S = load(curve_file, "results");
    C = S.results;
    [~, ib] = min(abs(double(C.x(:)) - double(rep_k_fig)));
    out = struct();
    out.mean_inside_def = double(C.mean_share_inside_def(ib));
    out.mean_inside_cali = double(C.mean_share_inside_cali(ib));
    out.mean_outside_def = 100 - out.mean_inside_def;
    out.mean_outside_cali = 100 - out.mean_inside_cali;
    return
end

out = compute_city_share_pair( ...
    sum(double(Rec.red_def_uc), 1), sum(double(Rec.red_cali_uc), 1), ...
    double(Re.national_red60_def(:, Re.rep_idx))', double(Re.national_red60_cali(:, Re.rep_idx))');
warning('Could not find EMT city-share curve file. Falling back to saved rep_k=%d EMT city-share results.', int32(Rec.rep_k));
end

function plot_region_pair_curves(ax, x, cube_def, cube_cali, region_ids_all, report_region_ids, report_region_names, rep_x, x_is_log, C)
idx = region_id_to_pos(region_ids_all, report_region_ids);
labels = cell(1, 2 * numel(idx));
for i = 1:numel(idx)
    y_def = squeeze(mean(cube_def(idx(i), :, :), 2, "omitnan"));
    y_cali = squeeze(mean(cube_cali(idx(i), :, :), 2, "omitnan"));
    plot(ax, x, y_def(:)', '--', 'Color', C(idx(i), :), 'LineWidth', 1.8);
    plot(ax, x, y_cali(:)', '-', 'Color', C(idx(i), :), 'LineWidth', 2.3);
    labels{2 * i - 1} = char(report_region_names(i) + " unconstrained");
    labels{2 * i} = char(report_region_names(i) + " constrained");
end
xline(ax, rep_x, '--', 'Color', [0.55 0.55 0.55], 'LineWidth', 1.2);
legend(ax, labels, 'Location', 'best', 'Box', 'off');
end

function plot_city_benefit_panel(fig_name, pos, benefit_cali, benefit_def, uc_names, uc_wup_index, ord_in, xlab, ttl)
benefit_cali = double(benefit_cali(:));
benefit_def = double(benefit_def(:));
delta = benefit_cali - benefit_def;
ord = double(ord_in(:));
labels = build_uc_labels(uc_names, uc_wup_index, ord);
fig = figure('Color', 'w', 'Position', pos, 'Name', fig_name);
ax = axes(fig); hold(ax, 'on');
vals = delta(ord);
barh(ax, vals(end:-1:1), 0.68, 'FaceColor', [0.33 0.33 0.33], 'EdgeColor', 'none');
xline(ax, 0, '-', 'Color', [0.55 0.55 0.55], 'LineWidth', 1.1);
set(ax, 'YTick', 1:numel(ord), 'YTickLabel', labels(end:-1:1), 'FontName', 'Arial', 'FontSize', 11, 'LineWidth', 1.0);
xlabel(ax, xlab, 'FontName', 'Arial', 'FontSize', 12);
ylabel(ax, 'GHS-WUP urban centres', 'FontName', 'Arial', 'FontSize', 12);
title(ax, ttl, 'FontName', 'Arial', 'FontSize', 13, 'Interpreter', 'none');
grid(ax, 'off');
ax.XMinorGrid = 'off';
ax.YMinorGrid = 'off';
box(ax, 'off');
end

function plot_city_benefit_population_order_panel(fig_name, pos, benefit_cali, benefit_def, ord_in, y_lim, ylab, ttl)
benefit_cali = double(benefit_cali(:));
benefit_def = double(benefit_def(:));
delta = benefit_cali - benefit_def;
ord = double(ord_in(:));
x = 1:numel(ord);
y = delta(ord);

pos_mask = y > 0;
neg_mask = y < 0;
zero_mask = ~pos_mask & ~neg_mask;

fig = figure('Color', 'w', 'Position', pos, 'Name', fig_name);
ax = axes(fig); hold(ax, 'on');

for i = 1:numel(x)
    plot(ax, [x(i) x(i)], [0 y(i)], '-', 'Color', [0.84 0.84 0.84], 'LineWidth', 0.7);
end

hPos = scatter(ax, x(pos_mask), y(pos_mask), 18, [0.18 0.46 0.72], 'filled', 'MarkerFaceAlpha', 0.90, 'MarkerEdgeColor', 'none');
hNeg = scatter(ax, x(neg_mask), y(neg_mask), 18, [0.80 0.33 0.22], 'filled', 'MarkerFaceAlpha', 0.90, 'MarkerEdgeColor', 'none');
hZero = scatter(ax, x(zero_mask), y(zero_mask), 12, [0.55 0.55 0.55], 'filled', 'MarkerFaceAlpha', 0.70, 'MarkerEdgeColor', 'none');
yline(ax, 0, '-', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.1);

set(ax, 'XLim', [1 numel(x)], ...
    'XTick', [], ...
    'XTickLabel', {}, ...
    'FontName', 'Arial', 'FontSize', 11, 'LineWidth', 1.0);
ax.XMinorTick = 'off';
ax.TickDir = 'out';
if isempty(y_lim)
    y_lim = compute_shared_ylim(y);
end
ylim(ax, y_lim);
ylabel(ax, ylab, 'FontName', 'Arial', 'FontSize', 12);
xlabel(ax, 'Cities by decreasing population', 'FontName', 'Arial', 'FontSize', 12);
title(ax, ttl, 'FontName', 'Arial', 'FontSize', 13, 'Interpreter', 'none');
grid(ax, 'off');
ax.XMinorGrid = 'off';
ax.YMinorGrid = 'off';
box(ax, 'off');
legend(ax, [hPos hNeg hZero], ...
    {'Positive additional benefit', 'Negative additional benefit', 'No difference'}, ...
    'Location', 'best', 'Box', 'off');
end

function out = compute_city_share_pair(city_total_def, city_total_cali, national_total_def, national_total_cali)
share_def = 100 * safe_divide_vector(double(city_total_def(:)), double(national_total_def(:)));
share_cali = 100 * safe_divide_vector(double(city_total_cali(:)), double(national_total_cali(:)));
out = struct();
out.mean_inside_def = mean(share_def, "omitnan");
out.mean_inside_cali = mean(share_cali, "omitnan");
out.mean_outside_def = 100 - out.mean_inside_def;
out.mean_outside_cali = 100 - out.mean_inside_cali;
end

function y = safe_divide_vector(a, b)
a = double(a(:));
b = double(b(:));
y = nan(size(a));
mask = isfinite(a) & isfinite(b) & abs(b) > eps;
y(mask) = a(mask) ./ b(mask);
end

function plot_city_share_inset(fig_name, pos, S, ttl)
fig = figure('Color', 'w', 'Position', pos, 'Name', fig_name);
ax = axes(fig); hold(ax, 'on');

vals = [S.mean_inside_def, S.mean_outside_def; ...
        S.mean_inside_cali, S.mean_outside_cali];
hb = barh(ax, vals, 'stacked', 'BarWidth', 0.62);
hb(1).FaceColor = [0.25 0.55 0.82];
hb(1).EdgeColor = 'none';
hb(2).FaceColor = [0.86 0.86 0.86];
hb(2).EdgeColor = 'none';

set(ax, 'XLim', [0 100], ...
    'YTick', [1 2], ...
    'YTickLabel', {'Unconstrained', 'Constrained'}, ...
    'FontName', 'Arial', 'FontSize', 10, 'LineWidth', 0.9);
xlabel(ax, 'Share of total reduction in GHS-WUP urban centres (%)', 'FontName', 'Arial', 'FontSize', 10);
title(ax, ttl, 'FontName', 'Arial', 'FontSize', 11, 'Interpreter', 'none');
grid(ax, 'off');
ax.XMinorGrid = 'off';
ax.YMinorGrid = 'off';
box(ax, 'off');
legend(ax, {'Inside cities', 'Outside cities'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');

text(ax, max(S.mean_inside_def / 2, 4), 1, sprintf('%.1f%%', S.mean_inside_def), ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Color', 'w', 'FontSize', 9, 'FontWeight', 'bold');
text(ax, max(S.mean_inside_cali / 2, 4), 2, sprintf('%.1f%%', S.mean_inside_cali), ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Color', 'w', 'FontSize', 9, 'FontWeight', 'bold');
end

function y_lim = compute_shared_ylim(values)
values = double(values(:));
values = values(isfinite(values));
if isempty(values)
    y_lim = [-1 1];
    return
end
y_min = min(values);
y_max = max(values);
if y_min == y_max
    pad = max(1, 0.1 * abs(y_max));
else
    pad = 0.05 * (y_max - y_min);
end
y_lim = [y_min - pad, y_max + pad];
end

function ord = sort_top_ord(values, top_n)
values = double(values(:));
[~, ord] = sort(values, 'descend', 'MissingPlacement', 'last');
ord = ord(1:min(top_n, numel(ord)));
end

function labels = build_uc_labels(uc_names, uc_wup_index, ord)
names = string(uc_names(:));
wup = string(uc_wup_index(:));
sel_names = names(ord);
labels = strings(numel(ord), 1);
for i = 1:numel(ord)
    if nnz(strcmpi(sel_names(i), sel_names)) > 1
        labels(i) = sel_names(i) + " [" + wup(ord(i)) + "]";
    else
        labels(i) = sel_names(i);
    end
end
end

function idx = region_id_to_pos(region_ids_all, report_region_ids)
idx = zeros(1, numel(report_region_ids));
for i = 1:numel(report_region_ids)
    idx(i) = find(region_ids_all == report_region_ids(i), 1, 'first');
end
end

function format_curve_axes(ax, x_is_log, xlab, ylab, ttl)
grid(ax, 'off');
ax.XMinorGrid = 'off';
ax.YMinorGrid = 'off';
box(ax, 'off');
set(ax, 'FontName', 'Arial', 'FontSize', 12, 'LineWidth', 1.0);
xlabel(ax, xlab, 'FontName', 'Arial', 'FontSize', 12);
ylabel(ax, ylab, 'FontName', 'Arial', 'FontSize', 12);
title(ax, ttl, 'FontName', 'Arial', 'FontSize', 13, 'Interpreter', 'none');
if x_is_log
    set(ax, 'XScale', 'log');
end
end

function C = get_region_palette()
C = [
    0.32 0.51 0.73
    0.89 0.47 0.20
    0.25 0.67 0.36
    0.84 0.15 0.16
    0.58 0.40 0.74
    0.55 0.34 0.29
    0.89 0.67 0.23
    0.45 0.74 0.75
    0.83 0.53 0.76
    0.55 0.63 0.80
    0.69 0.69 0.69
    0.74 0.74 0.13
    0.09 0.75 0.81
    0.86 0.37 0.34
    0.40 0.76 0.65
    ];
end

function Y = safe_divide_rows_local_plot(X, D)
Y = zeros(size(X));
mask = isfinite(D) & abs(D) > eps;
Y(mask) = X(mask) ./ D(mask);
Y(~isfinite(Y)) = 0;
end

function eval_data = load_access_eval_data_local_plot(road_path, sce_path, selected_sce_ids)
R = load(road_path, "RoadSystem_mat");
RoadSystem_mat = R.RoadSystem_mat;
init_data = make_accessibility_init_data_local_plot(RoadSystem_mat);

vars_in_file = who('-file', sce_path);
has_available_ids = ismember('available_sce_ids', vars_in_file);
info = whos('-file', sce_path, 'road_state');
if isempty(info)
    error('Cannot find road_state in %s', sce_path);
end
if numel(info.size) < 2
    n_file_sce = 0;
else
    n_file_sce = info.size(2);
end

if has_available_ids
    Sav = load(sce_path, "available_sce_ids");
    available_sce_ids = uint16(Sav.available_sce_ids(:)');
else
    available_sce_ids = [];
end

selected_sce_ids = uint16(selected_sce_ids(:)');
n_req = numel(selected_sce_ids);
if n_file_sce == 0
    has_sce = false(1, n_req);
    local_idx = zeros(1, n_req);
elseif ~isempty(available_sce_ids)
    [has_sce, local_idx] = ismember(selected_sce_ids, available_sce_ids);
elseif n_req > 0 && max(double(selected_sce_ids)) <= n_file_sce
    has_sce = true(1, n_req);
    local_idx = double(selected_sce_ids);
elseif n_req <= n_file_sce
    has_sce = true(1, n_req);
    local_idx = 1:n_req;
else
    error('Cannot align requested scenario IDs to %s', sce_path);
end

cols_to_load = double(local_idx(has_sce));
M = matfile(sce_path);
road_state = M.road_state(:, cols_to_load);
sel_hos_func = M.sel_hos_func(:, cols_to_load);
building_injuries = M.building_injuries(:, cols_to_load);

new_local_idx = zeros(size(local_idx));
new_local_idx(has_sce) = 1:nnz(has_sce);

eval_data = struct();
eval_data.selected_sce_ids = uint16(selected_sce_ids(:)');
eval_data.has_sce = logical(has_sce(:)');
eval_data.local_idx = double(new_local_idx(:)');
eval_data.RoadSystem_mat = RoadSystem_mat;
eval_data.init_data = init_data;
eval_data.road_state = road_state;
eval_data.sel_hos_func = sel_hos_func;
eval_data.building_injuries = building_injuries;
end

function init_data = make_accessibility_init_data_local_plot(RoadSystem)
N = size(RoadSystem.node_data, 1);
init_edge_time = RoadSystem.edge_data(:,4) ./ (RoadSystem.edge_data(:,6) * 1000 / 60);
new_vector = inf(N, 1);
new_vector(RoadSystem.hos_node(:,4)) = 0.0001;
init_data = struct();
init_data.init_edge_time = init_edge_time;
init_data.new_vector = new_vector;
end

function v = get_region_uc_lookup_local_plot(lookup, region_id)
span = lookup.region_offsets(region_id, :);
v = double(lookup.building_to_uc_id(span(1):span(2)));
end

function y = aggregate_inaccessible_injury_by_uc_local_plot(tt_build, injuries, uc_local, n_uc)
mask = tt_build > 60 & injuries > 0 & uc_local > 0;
y = zeros(n_uc, 1);
if any(mask)
    y = accumarray(double(uc_local(mask)), double(injuries(mask)), [n_uc 1], @sum, 0);
end
end

function sel_emt = get_ranked_emt_sites_local_plot(EMT_SEQ, isce, k_needed, potential_EMT)
sel_emt = zeros(0, size(potential_EMT, 2));
k_needed = floor(double(k_needed));
if k_needed <= 0 || numel(EMT_SEQ.order_idx) < isce
    return
end
stop_k = min(double(EMT_SEQ.stop_k(isce)), numel(EMT_SEQ.order_idx{isce}));
take_k = min(k_needed, stop_k);
if take_k <= 0
    return
end
sel_idx = double(EMT_SEQ.order_idx{isce}(1:take_k));
sel_emt = potential_EMT(sel_idx, :);
end

function ptime_out = calculate_PE_TT_with_selected_EMTs_local_plot(roadda_single, hos_func_single, RoadSystem, init_data, selected_EMTs)
if isempty(selected_EMTs)
    ptime_out = calculate_PE_TT(roadda_single, hos_func_single, RoadSystem, init_data);
    return
end
RoadSystem_temp = RoadSystem;
RoadSystem_temp.hos_node = [RoadSystem.hos_node; selected_EMTs];
hos_func_temp = [hos_func_single; true(size(selected_EMTs,1),1)];
init_data_temp = init_data;
init_data_temp.new_vector = init_data.new_vector;
init_data_temp.new_vector(selected_EMTs(:,4)) = 0.0001;
ptime_out = calculate_PE_TT(roadda_single, hos_func_temp, RoadSystem_temp, init_data_temp);
end

function add_if_dir(path_str)
if exist(path_str, "dir")
    addpath(path_str);
end
end
