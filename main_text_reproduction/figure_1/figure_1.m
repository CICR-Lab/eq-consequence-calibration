%% Figure 1
% Panels b-c are supported by the GIS files in map_support/.
% This script generates panels d-i from the local data/ folder.

% Session state is managed by the package entrypoints.

script_dir = fileparts(mfilename("fullpath"));
data_dir = fullfile(script_dir, "data");

%% Panels d-e
load(fullfile(data_dir, "AOI_build_road_post_results.mat"), ...
    "building_aoi_sim", "road_aoi_sim", "building_aoi_obs", "road_aoi_obs", ...
    "building_aoi_sim_defau", "road_aoi_sim_defau");
load(fullfile(data_dir, "aoi_info.mat"));

plot_aoi_interval_compare_defau( ...
    building_aoi_sim, building_aoi_obs, building_aoi_sim_defau, ...
    road_aoi_sim, road_aoi_obs, road_aoi_sim_defau, aoi_info);

%% Panels f-i
% Workspace cleanup is skipped inside the packaged wrapper flow.

load(fullfile(data_dir, "gid1_results_2025.mat"), "gid1_Fatality_post", "loss_post_gid1");

gid0_building_loss_post_2025 = sum(loss_post_gid1);
gid0_fatality_post_2025 = sum(gid1_Fatality_post);

load(fullfile(data_dir, "gid1_results_2012.mat"), "gid1_Fatality_post");
gid0_fatality_post_2012 = sum(gid1_Fatality_post);

load(fullfile(data_dir, "gid1_results_2016.mat"), "gid1_Fatality_post");
gid0_fatality_post_2016 = sum(gid1_Fatality_post);

gid1_building_loss_obs = [92 918 0 0 12 20 306 3686 20 631 0 1697 154 0 69] * 1e6;
gid0_building_loss_obs_2025 = sum(gid1_building_loss_obs);
gid0_fatality_obs_2025 = 3757;

gid0_fatality_obs_2012 = 38;
gid0_fatality_obs_2016 = 4;

plot_gid0_loss_posterior(gid0_building_loss_post_2025 / 1000000, gid0_building_loss_obs_2025 / 1000000)
xlabel('L(2025), million');

plot_gid0_loss_posterior(gid0_fatality_post_2025, gid0_fatality_obs_2025)
xlabel('F(2025)');

plot_gid0_loss_posterior(gid0_fatality_post_2016, gid0_fatality_obs_2016)
xlabel('F(2016)');

plot_gid0_loss_posterior(gid0_fatality_post_2012, gid0_fatality_obs_2012)
xlabel('F(2012)');

%% Local functions
function plot_aoi_interval_compare_defau(build_sim, build_obs, build_sim_de, road_sim, road_obs, road_sim_de, aoi_info)
    if nargin < 5 || isempty(aoi_info)
        na = numel(build_obs);
        aoi_labels = arrayfun(@(i) sprintf('AOI %d', i), 1:na, 'UniformOutput', false);
    else
        ids = aoi_info(:,1);
        aoi_labels = cellstr(num2str(ids));
    end

    na = numel(build_obs);

    if size(build_sim,1) == na
        s_build = build_sim;
    elseif size(build_sim,2) == na
        s_build = build_sim.';
    else
        error('build_sim dimensions do not match build_obs');
    end

    if size(road_sim,1) == na
        s_road = road_sim;
    elseif size(road_sim,2) == na
        s_road = road_sim.';
    else
        error('road_sim dimensions do not match road_obs');
    end

    if size(build_sim_de,1) == na
        s_build_de = build_sim_de;
    elseif size(build_sim_de,2) == na
        s_build_de = build_sim_de.';
    else
        error('build_sim_de dimensions do not match build_obs');
    end

    if size(road_sim_de,1) == na
        s_road_de = road_sim_de;
    elseif size(road_sim_de,2) == na
        s_road_de = road_sim_de.';
    else
        error('road_sim_de dimensions do not match road_obs');
    end

    qB = prctile(s_build, [2.5 50 97.5], 2);
    loB = qB(:,1);
    medB = qB(:,2);
    hiB = qB(:,3);

    qR = prctile(s_road, [2.5 50 97.5], 2);
    loR = qR(:,1);
    medR = qR(:,2);
    hiR = qR(:,3);

    qB_de = prctile(s_build_de, [2.5 50 97.5], 2);
    loB_de = qB_de(:,1);
    medB_de = qB_de(:,2);
    hiB_de = qB_de(:,3);

    qR_de = prctile(s_road_de, [2.5 50 97.5], 2);
    loR_de = qR_de(:,1);
    medR_de = qR_de(:,2);
    hiR_de = qR_de(:,3);

    [~, order] = sortrows([build_obs, medB], 'descend');
    loB = loB(order);
    medB = medB(order);
    hiB = hiB(order);
    obsB = build_obs(order);
    loB_de = loB_de(order);
    medB_de = medB_de(order);
    hiB_de = hiB_de(order);

    loR = loR(order);
    medR = medR(order);
    hiR = hiR(order);
    loR_de = loR_de(order);
    medR_de = medR_de(order);
    hiR_de = hiR_de(order);
    obsR = road_obs(order);
    labels_sorted = aoi_labels(order);

    x = 1:na;
    col_build = [0.20 0.45 0.85];
    col_road = [0.90 0.50 0.10];

    figure('Color', 'w', 'Position', [100 100 900 600]);

    subplot(1,2,1); hold on;
    for i = 1:na
        plot([x(i) x(i)], [loB_de(i) hiB_de(i)], '-', 'Color', [0.7 0.7 0.7], 'LineWidth', 3);
    end
    plot(x, medB_de, 'o', 'MarkerSize', 6, 'MarkerFaceColor', [0.7 0.7 0.7], 'MarkerEdgeColor', [0.7 0.7 0.7]);
    for i = 1:na
        plot([x(i) x(i)], [loB(i) hiB(i)], '-', 'Color', col_build, 'LineWidth', 1.5);
    end
    plot(x, medB, 'x', 'MarkerSize', 9, 'MarkerFaceColor', col_build, 'MarkerEdgeColor', col_build);
    plot(x, obsB, 'd', 'MarkerSize', 7, 'MarkerFaceColor', 'none', 'MarkerEdgeColor', col_road, 'LineWidth', 1.2);
    xlim([0.5 na+0.5]);
    ylabel('Collapsed buildings');
    xlabel('AOI');
    grid off; box off;

    subplot(1,2,2); hold on;
    for i = 1:na
        plot([x(i) x(i)], [loR_de(i) hiR_de(i)], '-', 'Color', [0.7 0.7 0.7], 'LineWidth', 3);
    end
    plot(x, medR_de, 'o', 'MarkerSize', 6, 'MarkerFaceColor', [0.7 0.7 0.7], 'MarkerEdgeColor', [0.7 0.7 0.7]);
    for i = 1:na
        plot([x(i) x(i)], [loR(i) hiR(i)], '-', 'Color', col_build, 'LineWidth', 1.5);
    end
    plot(x, medR, 'x', 'MarkerSize', 9, 'MarkerFaceColor', col_build, 'MarkerEdgeColor', col_build);
    plot(x, obsR, 'd', 'MarkerSize', 7, 'MarkerFaceColor', 'none', 'MarkerEdgeColor', col_road, 'LineWidth', 1.2);
    xlim([0.5 na+0.5]);
    xlabel('AOI');
    ylabel('Closed road segments');
    set(gca, 'XTick', x, 'XTickLabel', labels_sorted);
    grid off; box off;
end

function S = plot_gid0_loss_posterior(post_samples, obs_value, varargin)
    p = inputParser;
    addParameter(p, 'Title', 'National posterior', @(x)ischar(x)||isstring(x));
    addParameter(p, 'Bins', [], @(x) isempty(x) || (isscalar(x)&&x>0));
    addParameter(p, 'LogY', false, @islogical);
    addParameter(p, 'SaveAs', '', @(x)ischar(x)||isstring(x));
    parse(p, varargin{:});
    nbins = p.Results.Bins;
    useLog = p.Results.LogY;

    x = max(post_samples(:), 0);
    obs = max(double(obs_value), 0);

    S.med = median(x);
    S.pi80_lo = max(0, prctile(x, 10));
    S.pi80_hi = prctile(x, 90);
    S.pi90_lo = max(0, prctile(x, 5));
    S.pi90_hi = prctile(x, 95);
    S.pi95_lo = max(0, prctile(x, 2.5));
    S.pi95_hi = prctile(x, 97.5);
    S.obs = obs;

    if isempty(nbins)
        n = numel(x);
        if n > 1
            h = 2 * iqr(x) / (n^(1/3));
            if h > 0
                nbins = max(10, ceil((max(x) - 0) / h));
            else
                nbins = 30;
            end
        else
            nbins = 30;
        end
    end

    figure('Color', 'w', 'Position', [120 100 860 540]);
    ax = axes; hold(ax, 'on');

    if ~useLog
        histogram(ax, x, nbins, 'Normalization', 'pdf', ...
            'FaceColor', [0.75 0.83 0.98], 'EdgeColor', 'none', ...
            'BinLimits', [0 max(x)]);
    else
        pos = x(x > 0);
        if isempty(pos), pos = 1; end
        xmin = min(pos);
        xmax = max(x);
        edges = logspace(log10(xmin), log10(max(xmax, xmin)), nbins+1);
        histogram(ax, x, edges, 'Normalization', 'pdf', ...
            'FaceColor', [0.75 0.83 0.98], 'EdgeColor', 'none');
        set(ax, 'XScale', 'log');
    end

    try
        [f, xi] = ksdensity(x, 'Support', 'positive', 'BoundaryCorrection', 'reflection');
    catch
        z = log1p(x);
        zg = linspace(min(z), max(z), 512);
        [fz, zz] = ksdensity(z, zg);
        xi = exp(zz) - 1;
        f = fz / trapz(xi, fz);
    end
    plot(ax, xi, f, 'b-', 'LineWidth', 2.0);

    yhi = ylim(ax);
    set(ax, 'YLim', yhi);

    x_eps = 0;
    if useLog
        pos = x(x > 0);
        if isempty(pos), pos = 1; end
        x_eps = max(min(pos) * 0.9, 1e-12);
    end

    p95 = plotPIBandV(ax, max(S.pi95_lo, x_eps), max(S.pi95_hi, x_eps), yhi(2), [0.80 0.80 0.80], 0.25);
    p90 = plotPIBandV(ax, max(S.pi90_lo, x_eps), max(S.pi90_hi, x_eps), yhi(2), [0.60 0.60 0.60], 0.18);
    p80 = plotPIBandV(ax, max(S.pi80_lo, x_eps), max(S.pi80_hi, x_eps), yhi(2), [0.30 0.30 0.30], 0.12);
    uistack([p95 p90 p80], 'bottom');

    med_line = S.med;
    obs_line = obs;
    if useLog
        med_line = max(med_line, x_eps);
        obs_line = max(obs_line, x_eps);
    end
    xline(ax, med_line, 'k-', 'LineWidth', 1.8);
    xline(ax, obs_line, 'r-', 'LineWidth', 1.8);

    try
        ax.YAxis.Visible = 'off';
    catch
        set(ax, 'YTick', [], 'YColor', [1 1 1]);
    end
    box off;
    grid off;
end

function h = plotPIBandV(ax, lo, hi, yhi, gray, alpha)
    xl = xlim(ax);
    lo = max(lo, 0);
    hi = max(hi, lo);
    yl = ylim(ax);
    X = [lo hi hi lo];
    Y = [yl(1) yl(1) yhi yhi];
    h = patch('XData', X, 'YData', Y, 'FaceColor', gray, ...
              'EdgeColor', 'none', 'FaceAlpha', alpha, 'Parent', ax);
    xlim(ax, xl);
end
