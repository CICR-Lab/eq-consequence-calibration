function out = run_figure_3()
%RUN_FIGURE_3 Generate the current main Figure 3 panel set.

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
run(fullfile(script_dir, "figure_3.m"));
figs_after = findall(groot, 'Type', 'figure');
figs_new = setdiff(figs_after, figs_before);
figs_new = sort_figures_by_number(figs_new);

if numel(figs_new) < 5
    error('Figure 3 wrapper expected 5 figures, found %d.', numel(figs_new));
end

for i = 1:numel(figs_new)
    ax = findall(figs_new(i), 'Type', 'axes');
    for j = 1:numel(ax)
        title(ax(j), '');
    end
end

paths.a = fullfile(panel_dir, "fig3_panel_a.png");
paths.c = fullfile(panel_dir, "fig3_panel_c.png");
paths.b = fullfile(panel_dir, "fig3_panel_b.png");
paths.d = fullfile(panel_dir, "fig3_panel_d.png");
paths.e = fullfile(panel_dir, "fig3_panel_e.png");

export_figure_png(figs_new(1), paths.a);
export_figure_png(figs_new(2), paths.c);
export_figure_png(figs_new(3), paths.b);
export_figure_png(figs_new(4), paths.d);
export_figure_png(figs_new(5), paths.e);

out.panels = paths;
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
