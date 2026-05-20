package_root = pwd;
if ~isfolder(fullfile(package_root, "model_demo")) || ~isfolder(fullfile(package_root, "main_text_reproduction"))
    error('Run this script from the package root directory.');
end

fprintf('\nRunning model demos...\n');
addpath(fullfile(package_root, "model_demo"));
demo_loss_fatality();
demo_accessibility();

fprintf('\nRunning main-text figure reproduction...\n');
run(fullfile(package_root, "main_text_reproduction", "run_all_figures.m"));

fprintf('\nRunning Table 1 reproduction...\n');
addpath(fullfile(package_root, "main_text_reproduction", "table_1"));
table1_out = run_table_1(); %#ok<NASGU>

fprintf('\nPackage outputs written under:\n');
fprintf('  %s\n', fullfile(package_root, "model_demo", "outputs"));
fprintf('  %s\n', fullfile(package_root, "main_text_reproduction", "figure_1", "outputs", "panels"));
fprintf('  %s\n', fullfile(package_root, "main_text_reproduction", "figure_2", "outputs", "panels"));
fprintf('  %s\n', fullfile(package_root, "main_text_reproduction", "figure_3", "outputs", "panels"));
fprintf('  %s\n', fullfile(package_root, "main_text_reproduction", "figure_4", "outputs", "panels"));
fprintf('  %s\n', fullfile(package_root, "main_text_reproduction", "table_1", "outputs"));
