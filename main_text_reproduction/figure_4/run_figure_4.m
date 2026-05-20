function out = run_figure_4()
%RUN_FIGURE_4 Generate the current main Figure 4 panel set.

script_dir = fileparts(mfilename("fullpath"));
pkg_dir = fileparts(script_dir);
addpath(fullfile(pkg_dir, "utils"));
addpath(fullfile(script_dir, "source"));

out_dir = fullfile(script_dir, "outputs");
cleanup_output_dir(out_dir);
panel_dir = fullfile(out_dir, "panels");
if ~exist(panel_dir, "dir")
    mkdir(panel_dir);
end

close all force
figs_before = findall(groot, 'Type', 'figure');
run(fullfile(script_dir, "source", "plot_fig4_experiment_panels_v4.m"));
figs_after = findall(groot, 'Type', 'figure');
figs_new = setdiff(figs_after, figs_before);

fig_build_nat = find_fig_by_name(figs_new, "Fig4_1_Building_National_Compare");
fig_build_is = find_fig_by_name(figs_new, "Fig4_1a_Building_CityShareInset");
fig_road_nat = find_fig_by_name(figs_new, "Fig4_2_Road_National_Compare");
fig_road_is = find_fig_by_name(figs_new, "Fig4_2a_Road_CityShareInset");
fig_emt_nat = find_fig_by_name(figs_new, "Fig4_3_EMT_National_Compare");
fig_emt_is = find_fig_by_name(figs_new, "Fig4_3a_EMT_CityShareInset");
fig_build_city = find_fig_by_name(figs_new, "Fig4_7_Building_City_AllByPopulation");
fig_road_city = find_fig_by_name(figs_new, "Fig4_8_Road_City_AllByPopulation");
fig_emt_city = find_fig_by_name(figs_new, "Fig4_9_EMT_City_AllByPopulation");

format_main_curve(fig_build_nat, 'Retrofitted URM floor area (%)', 'Reduction in AAF (%)');
format_main_curve(fig_road_nat, 'Reopened disrupted road length (%)', 'Reduction in injured people with t_h > 1 h (%)');
format_main_curve(fig_emt_nat, 'Deployed EMT sites (number)', 'Reduction in injured people with t_h > 1 h (%)');
remove_all_titles(fig_build_is);
remove_all_titles(fig_road_is);
remove_all_titles(fig_emt_is);
remove_all_titles(fig_build_city);
remove_all_titles(fig_road_city);
remove_all_titles(fig_emt_city);

paths.a = fullfile(panel_dir, "fig4_panel_a.png");
paths.a_inset = fullfile(panel_dir, "fig4_panel_a_inset.png");
paths.c = fullfile(panel_dir, "fig4_panel_c.png");
paths.c_inset = fullfile(panel_dir, "fig4_panel_c_inset.png");
paths.e = fullfile(panel_dir, "fig4_panel_e.png");
paths.e_inset = fullfile(panel_dir, "fig4_panel_e_inset.png");
paths.b = fullfile(panel_dir, "fig4_panel_b.png");
paths.d = fullfile(panel_dir, "fig4_panel_d.png");
paths.f = fullfile(panel_dir, "fig4_panel_f.png");

export_figure_png(fig_build_nat, paths.a);
export_figure_png(fig_build_is, paths.a_inset);
export_figure_png(fig_road_nat, paths.c);
export_figure_png(fig_road_is, paths.c_inset);
export_figure_png(fig_emt_nat, paths.e);
export_figure_png(fig_emt_is, paths.e_inset);
export_figure_png(fig_build_city, paths.b);
export_figure_png(fig_road_city, paths.d);
export_figure_png(fig_emt_city, paths.f);

out.panels = paths;
end

function fig = find_fig_by_name(figs, fig_name)
fig = [];
for i = 1:numel(figs)
    if strcmp(string(figs(i).Name), string(fig_name))
        fig = figs(i);
        return
    end
end
error('Could not find Figure 4 source window: %s', char(fig_name));
end

function format_main_curve(fig_handle, xlab, ylab)
remove_all_titles(fig_handle);
ax = findall(fig_handle, 'Type', 'axes');
ax = ax(1);
xlabel(ax, xlab, 'FontName', 'Arial', 'FontSize', 12);
ylabel(ax, ylab, 'FontName', 'Arial', 'FontSize', 12);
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
