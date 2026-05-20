pkg_dir = fileparts(mfilename("fullpath"));

addpath(fullfile(pkg_dir, "utils"));
addpath(fullfile(pkg_dir, "figure_1"));
addpath(fullfile(pkg_dir, "figure_2"));
addpath(fullfile(pkg_dir, "figure_3"));
addpath(fullfile(pkg_dir, "figure_4"));

out1 = run_figure_1(); %#ok<NASGU>
out2 = run_figure_2(); %#ok<NASGU>
out3 = run_figure_3(); %#ok<NASGU>
out4 = run_figure_4(); %#ok<NASGU>

fprintf('\nPanel exports written under each figure folder:\n');
fprintf('  %s\n', fullfile(pkg_dir, "figure_1", "outputs", "panels"));
fprintf('  %s\n', fullfile(pkg_dir, "figure_2", "outputs", "panels"));
fprintf('  %s\n', fullfile(pkg_dir, "figure_3", "outputs", "panels"));
fprintf('  %s\n', fullfile(pkg_dir, "figure_4", "outputs", "panels"));
