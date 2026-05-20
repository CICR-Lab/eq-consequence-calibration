function out = run_figure_1()
%RUN_FIGURE_1 Generate the current main Figure 1 panel set.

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

fig_a = build_panel_a();
[fig_b, fig_c] = build_observation_maps(fullfile(script_dir, "map_support"));

close_targets = [fig_a fig_b fig_c];
figs_before = findall(groot, 'Type', 'figure');
run(fullfile(script_dir, "figure_1.m"));
figs_after = findall(groot, 'Type', 'figure');
figs_new = setdiff(figs_after, figs_before);
figs_new = sort_figures_by_number(figs_new);

if numel(figs_new) < 5
    error('Figure 1 wrapper expected 5 MATLAB figures for panels d-i, found %d.', numel(figs_new));
end

paths.a = fullfile(panel_dir, "fig1_panel_a.png");
paths.b = fullfile(panel_dir, "fig1_panel_b.png");
paths.c = fullfile(panel_dir, "fig1_panel_c.png");
paths.d = fullfile(panel_dir, "fig1_panel_d.png");
paths.e = fullfile(panel_dir, "fig1_panel_e.png");
paths.f = fullfile(panel_dir, "fig1_panel_f.png");
paths.g = fullfile(panel_dir, "fig1_panel_g.png");
paths.h = fullfile(panel_dir, "fig1_panel_h.png");
paths.i = fullfile(panel_dir, "fig1_panel_i.png");
tmp_de = fullfile(panel_dir, "tmp_fig1_panel_de.png");

export_figure_png(fig_a, paths.a);
export_figure_png(fig_b, paths.b);
export_figure_png(fig_c, paths.c);
export_figure_png(figs_new(1), tmp_de);
split_double_panel(tmp_de, paths.d, paths.e);
export_figure_png(figs_new(2), paths.f);
export_figure_png(figs_new(3), paths.g);
export_figure_png(figs_new(4), paths.h);
export_figure_png(figs_new(5), paths.i);
if isfile(tmp_de)
    delete(tmp_de);
end

out.panels = paths;

close(close_targets(ishandle(close_targets)));
end

function fig = build_panel_a()
fig = figure('Color', 'w', 'Position', [100 100 900 340], 'Name', 'Figure1_panel_a');
ax = axes('Parent', fig, 'Position', [0 0 1 1], 'Visible', 'off'); %#ok<NASGU>

grey = [0.86 0.86 0.86];
gold = [0.98 0.73 0.12];
red = [0.80 0.10 0.10];

box_with_text([0.05 0.74 0.20 0.14], "Ground motion", grey, [0.55 0.55 0.55], 1.0);
box_with_text([0.37 0.74 0.23 0.14], sprintf('Ground failure\n- Landslide\n- Liquefaction'), grey, [0.55 0.55 0.55], 1.0);
box_with_text([0.05 0.43 0.20 0.14], "Building damage", grey, gold, 2.0);
box_with_text([0.37 0.43 0.20 0.14], sprintf('Road segment\ndisruption'), grey, gold, 2.0);
box_with_text([0.02 0.14 0.16 0.14], sprintf('Direct building\nlosses'), grey, red, 2.0);
box_with_text([0.22 0.14 0.14 0.14], "Fatalities", grey, red, 2.0);
box_with_text([0.41 0.14 0.14 0.14], sprintf('Injured\npeople'), grey, [0.55 0.55 0.55], 1.0);
box_with_text([0.60 0.14 0.25 0.14], sprintf('Travel time to a\nfunctioning hospital'), grey, [0.55 0.55 0.55], 1.0);

add_arrow([0.15 0.74], [0.15 0.57]);
add_arrow([0.49 0.74], [0.49 0.57]);
add_arrow([0.25 0.81], [0.37 0.81]);
add_arrow([0.17 0.74], [0.41 0.57]);
add_arrow([0.41 0.74], [0.17 0.57]);
add_arrow([0.25 0.50], [0.37 0.50]);
add_arrow([0.15 0.43], [0.10 0.28]);
add_arrow([0.25 0.43], [0.29 0.28]);
add_arrow([0.25 0.43], [0.46 0.28]);
add_arrow([0.57 0.50], [0.68 0.28]);
add_arrow([0.25 0.43], [0.69 0.28]);
add_arrow([0.48 0.43], [0.48 0.28]);

annotation(fig, 'rectangle', [0.02 0.05 0.28 0.09], 'FaceColor', 'w', 'EdgeColor', [0.1 0.1 0.1], 'LineWidth', 1.0);
annotation(fig, 'rectangle', [0.34 0.05 0.25 0.09], 'FaceColor', 'w', 'EdgeColor', [0.1 0.1 0.1], 'LineWidth', 1.0);
annotation(fig, 'rectangle', [0.03 0.072 0.015 0.048], 'FaceColor', 'none', 'EdgeColor', gold, 'LineWidth', 2.0);
annotation(fig, 'rectangle', [0.35 0.072 0.015 0.048], 'FaceColor', 'none', 'EdgeColor', red, 'LineWidth', 2.0);
annotation(fig, 'textbox', [0.05 0.064 0.24 0.05], 'String', 'With satellite-mapped observations', 'EdgeColor', 'none', 'FontSize', 10, 'FontName', 'Helvetica');
annotation(fig, 'textbox', [0.37 0.064 0.21 0.05], 'String', 'With independent benchmarks', 'EdgeColor', 'none', 'FontSize', 10, 'FontName', 'Helvetica');
end

function box_with_text(pos, txt, face_col, edge_col, line_w)
annotation('textbox', pos, ...
    'String', txt, ...
    'BackgroundColor', face_col, ...
    'EdgeColor', edge_col, ...
    'LineWidth', line_w, ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'FontName', 'Helvetica', ...
    'FontSize', 12, ...
    'FitBoxToText', 'off');
end

function add_arrow(p0, p1)
annotation('arrow', [p0(1) p1(1)], [p0(2) p1(2)], ...
    'Color', [0.45 0.45 0.45], ...
    'LineWidth', 1.2, ...
    'HeadLength', 7, ...
    'HeadWidth', 7);
end

function [fig_b, fig_c] = build_observation_maps(map_dir)
T = readtable(fullfile(map_dir, "matched_aois_da_bds_rds.csv"));
S = shaperead(fullfile(map_dir, "MMR-1.shp"));

fig_b = draw_obs_map(S, T.lon, T.lat, T.obs_building, ...
    ["0", "1-20", "21-80", "81-140"], [18 50 95 160], ...
    [0 20 80 140], "Observed collapsed buildings");
fig_c = draw_obs_map(S, T.lon, T.lat, T.obs_road, ...
    ["0", "1", "2", "3"], [18 50 95 160], ...
    [0 1 2 3], "Observed disrupted road segments");
end

function fig = draw_obs_map(region_shp, lon, lat, values, legend_labels, size_values, class_keys, legend_title)
fig = figure('Color', 'w', 'Position', [120 120 360 520]);
ax = axes('Parent', fig, 'Position', [0.12 0.10 0.78 0.82]); hold(ax, 'on');
draw_regions(ax, region_shp);
plot_points(ax, lon, lat, values, class_keys, size_values);
axis(ax, [94.6 98.1 20.2 23.9]);
axis(ax, 'equal');
axis(ax, 'off');
text(ax, 95.00, 23.05, 'Sagaing Region', 'Color', [0.60 0.60 0.60], 'FontSize', 11, 'FontName', 'Helvetica');
text(ax, 95.15, 20.70, 'Mandalay Region', 'Color', [0.60 0.60 0.60], 'FontSize', 11, 'FontName', 'Helvetica');
text(ax, 97.00, 22.85, 'Shan State', 'Color', [0.60 0.60 0.60], 'FontSize', 11, 'FontName', 'Helvetica');

inset = axes('Parent', fig, 'Position', [0.08 0.80 0.22 0.16]); hold(inset, 'on');
draw_regions(inset, region_shp);
plot(inset, lon, lat, '.', 'Color', [0.95 0.60 0.20], 'MarkerSize', 7);
rectangle(inset, 'Position', [94.6 20.2 3.5 3.7], 'EdgeColor', [0.25 0.25 0.25], 'LineWidth', 1.0);
axis(inset, [92 102 9 29]);
axis(inset, 'equal');
axis(inset, 'off');

h = gobjects(numel(legend_labels), 1);
for i = 1:numel(legend_labels)
    h(i) = scatter(ax, nan, nan, size_values(i), 'o', ...
        'MarkerFaceColor', face_color_for_class(i), ...
        'MarkerEdgeColor', [0.96 0.55 0.10], ...
        'LineWidth', 1.2);
end
lg = legend(ax, h, cellstr(legend_labels), 'Location', 'southeast', 'Box', 'on', 'FontSize', 9);
lg.Title.String = legend_title;
end

function draw_regions(ax, region_shp)
for i = 1:numel(region_shp)
    x = region_shp(i).X;
    y = region_shp(i).Y;
    patch(ax, x, y, [0.94 0.94 0.94], 'EdgeColor', [0.55 0.55 0.55], 'LineWidth', 0.8);
end
end

function plot_points(ax, lon, lat, values, class_keys, size_values)
for i = 1:numel(values)
    key = find_class(values(i), class_keys);
    scatter(ax, lon(i), lat(i), size_values(key), 'o', ...
        'MarkerFaceColor', face_color_for_class(key), ...
        'MarkerEdgeColor', [0.96 0.55 0.10], ...
        'LineWidth', 1.2);
end
end

function key = find_class(v, class_keys)
if numel(class_keys) == 4 && all(class_keys == [0 20 80 140])
    if v <= 0
        key = 1;
    elseif v <= 20
        key = 2;
    elseif v <= 80
        key = 3;
    else
        key = 4;
    end
else
    key = find(class_keys == v, 1, 'first');
    if isempty(key)
        key = 1;
    end
end
end

function c = face_color_for_class(idx)
palette = [
    0.99 0.94 0.84
    1.00 0.84 0.64
    1.00 0.71 0.40
    1.00 0.56 0.20
    ];
c = palette(idx, :);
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
