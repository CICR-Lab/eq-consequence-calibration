function out = run_figure_2()
%RUN_FIGURE_2 Generate the current main Figure 2 panel set.

script_dir = fileparts(mfilename("fullpath"));
pkg_dir = fileparts(script_dir);
addpath(script_dir);
addpath(fullfile(pkg_dir, "utils"));

out_dir = fullfile(script_dir, "outputs");
cleanup_output_dir(out_dir);
panel_dir = fullfile(out_dir, "panels");
if ~exist(panel_dir, "dir")
    mkdir(panel_dir);
end

close all force
figs_before = findall(groot, 'Type', 'figure');
run(fullfile(script_dir, "figure_2.m"));
if ~exist("city_risk", "var")
    error('Figure 2 script did not return the expected city_risk structure.');
end
figs_after = findall(groot, 'Type', 'figure');
figs_new = setdiff(figs_after, figs_before);
figs_new = sort_figures_by_number(figs_new);

if numel(figs_new) < 5
    error('Figure 2 wrapper expected 5 MATLAB figures, found %d.', numel(figs_new));
end

fig_a = figs_new(1);
fig_b = figs_new(3);
fig_ef = figs_new(5);
remove_all_titles(fig_a);
remove_all_titles(fig_b);
remove_all_titles(fig_ef);
add_city_rank_inset(fig_a, city_risk.aaf_def, city_risk.aaf_cal);
add_city_rank_inset(fig_b, city_risk.aal_def, city_risk.aal_cal);

[gem_data, region_id] = load_gem_data_for_flows(script_dir);
fig_c = build_rank_flow_figure(gem_data.fatalities, gem_data.cali_fata, 'Top-decile AAF cells');
fig_d = build_rank_flow_figure(gem_data.losses, gem_data.cali_losses, 'Top-decile AAL cells');

paths.a = fullfile(panel_dir, "fig2_panel_a.png");
paths.b = fullfile(panel_dir, "fig2_panel_b.png");
paths.c = fullfile(panel_dir, "fig2_panel_c.png");
paths.d = fullfile(panel_dir, "fig2_panel_d.png");
paths.e = fullfile(panel_dir, "fig2_panel_e.png");
paths.f = fullfile(panel_dir, "fig2_panel_f.png");
tmp_ef = fullfile(panel_dir, "tmp_fig2_panel_ef.png");

export_figure_png(fig_a, paths.a);
export_figure_png(fig_b, paths.b);
export_figure_png(fig_c, paths.c);
export_figure_png(fig_d, paths.d);
export_figure_png(fig_ef, tmp_ef);
split_double_panel(tmp_ef, paths.e, paths.f);
if isfile(tmp_ef)
    delete(tmp_ef);
end

out.panels = paths;
end

function add_city_rank_inset(fig_handle, values_u, values_c)
values_u = double(values_u(:));
values_c = double(values_c(:));
[~, ord_c] = sort(values_c, 'descend');
[~, ord_u] = sort(values_u, 'descend');
rank_c = zeros(size(values_c));
rank_u = zeros(size(values_u));
rank_c(ord_c) = 1:numel(ord_c);
rank_u(ord_u) = 1:numel(ord_u);
top_n = ceil(0.25 * numel(rank_c));
is_top = rank_c <= top_n;

ax = axes('Parent', fig_handle, 'Position', [0.34 0.14 0.18 0.18]); hold(ax, 'on');
scatter(ax, rank_c(~is_top), rank_u(~is_top), 20, [0.70 0.70 0.70], 'filled', ...
    'MarkerFaceAlpha', 0.75, 'MarkerEdgeColor', 'none');
scatter(ax, rank_c(is_top), rank_u(is_top), 20, [0.93 0.53 0.18], 'filled', ...
    'MarkerFaceAlpha', 0.90, 'MarkerEdgeColor', 'none');
mx = max(rank_c);
my = max(rank_u);
plot(ax, [0 mx], [0 mx], '--', 'Color', [0.20 0.20 0.20], 'LineWidth', 1.0);
axis(ax, [0 mx 0 my]);
axis(ax, 'square');
set(ax, 'Box', 'on', 'FontName', 'Helvetica', 'FontSize', 9, 'LineWidth', 0.75);
xlabel(ax, 'Constrained rank');
ylabel(ax, 'Unconstrained rank');
end

function [gem_data, region_id] = load_gem_data_for_flows(script_dir)
result_dir = fullfile(script_dir, "data");
gem_shp = shaperead(fullfile(result_dir, "mmr_gem_risk_map_with_cali_default.shp"));
gem_data.lon_lat = [[gem_shp.lon]', [gem_shp.lat]'];
gem_data.losses = [gem_shp.losses]';
gem_data.fatalities = [gem_shp.fatalities]';
gem_data.cali_losses = [gem_shp.loss_sum]';
gem_data.cali_fata = [gem_shp.fata_sum]';
gid = map_building_gid(gem_data.lon_lat, fullfile(result_dir, "MMR-3.shp"));
has_gid = gid(:, 1) > 0;
gem_data.losses = gem_data.losses(has_gid, :);
gem_data.fatalities = gem_data.fatalities(has_gid, :);
gem_data.cali_losses = gem_data.cali_losses(has_gid, :);
gem_data.cali_fata = gem_data.cali_fata(has_gid, :);
region_id = double(gid(has_gid, 1));
end

function fig = build_rank_flow_figure(risk_base, risk_post, xlab)
risk_base = double(risk_base(:));
risk_post = double(risk_post(:));
risk_base(~isfinite(risk_base)) = 0;
risk_post(~isfinite(risk_post)) = 0;

N = numel(risk_base);
K = round(0.10 * N);
[~, idx_top_base] = sort(risk_base, 'descend');
[~, idx_top_post] = sort(risk_post, 'descend');
idx_top_base = idx_top_base(1:K);
idx_top_post = idx_top_post(1:K);

others_row = K + 1;
idx_union = unique([idx_top_base; idx_top_post]);
bg_left = nan(K + 1, 1);
bg_right = nan(K + 1, 1);
bg_left(1:K) = risk_base(idx_top_base);
bg_right(1:K) = risk_base(idx_top_post);
all_idx = (1:N).';
bg_left(others_row) = mean(risk_base(setdiff(all_idx, idx_top_base)), 'omitnan');
bg_right(others_row) = mean(risk_base(setdiff(all_idx, idx_top_post)), 'omitnan');
rows_left = others_row * ones(numel(idx_union), 1);
rows_right = others_row * ones(numel(idx_union), 1);
for i = 1:numel(idx_union)
    pos = find(idx_top_base == idx_union(i), 1);
    if ~isempty(pos)
        rows_left(i) = pos;
    end
    pos = find(idx_top_post == idx_union(i), 1);
    if ~isempty(pos)
        rows_right(i) = pos;
    end
end

fig = figure('Color', 'w', 'Position', [100 100 360 860]);
ax = axes('Parent', fig, 'Position', [0.20 0.08 0.68 0.86]); hold(ax, 'on');
imagesc(ax, [1 2], 1:(K + 1), [bg_left bg_right]);
colormap(ax, parula(256));
set(ax, 'YDir', 'reverse');

rb = risk_base(idx_union);
rb_min = min(rb);
rb_max = max(rb);
cmap = parula(256);
for i = 1:numel(idx_union)
    val = (risk_base(idx_union(i)) - rb_min) / max(rb_max - rb_min, eps);
    c_idx = max(1, min(256, round(1 + val * 255)));
    plot(ax, [1 2], [rows_left(i) rows_right(i)], '-', ...
        'Color', cmap(c_idx, :), 'LineWidth', 5.0);
end

xlim(ax, [0.5 2.5]);
ylim(ax, [0.5 others_row + 0.5]);
set(ax, 'XTick', [1 2], 'XTickLabel', {'GEM', 'Constrained'}, ...
    'YTick', [1 10 20 30 40 others_row], ...
    'YTickLabel', {'Rank 1', 'Rank 10', 'Rank 20', 'Rank 30', 'Rank 40', sprintf('Rank %d\nOthers', K)}, ...
    'FontName', 'Helvetica', 'FontSize', 11, 'LineWidth', 0.8);
xlabel(ax, xlab);
box(ax, 'on');
grid(ax, 'off');
end

function split_double_panel(full_img_path, left_path, right_path)
img = imread(full_img_path);
ncol = size(img, 2);
cut = floor(ncol / 2);
left_img = img(:, 1:cut, :);
right_img = img(:, cut+1:end, :);
imwrite(left_img, left_path);
imwrite(right_img, right_path);
end

function remove_all_titles(fig_handle)
objs = findall(fig_handle, '-property', 'Title');
for i = 1:numel(objs)
    try
        title(objs(i), '');
    catch
    end
end
end

function cleanup_output_dir(out_dir)
if ~exist(out_dir, "dir")
    mkdir(out_dir);
    return
end
delete_all_files_in_dir(out_dir);
panel_dir = fullfile(out_dir, "panels");
if exist(panel_dir, "dir")
    delete_all_files_in_dir(panel_dir);
end
end

function delete_all_files_in_dir(target_dir)
items = dir(target_dir);
for i = 1:numel(items)
    if items(i).isdir
        continue
    end
    delete(fullfile(target_dir, items(i).name));
end
end
