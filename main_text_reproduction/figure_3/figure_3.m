%% Figure 3
% Session state is managed by the package entrypoints.

script_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(fileparts(script_dir), "utils"));

city_names = {'Ayeyarwady'	'Bago'	'Chin'	'Kachin'	'Kayah'	'Kayin'	'Magway'	'Mandalay'	'Mon'	'Naypyitaw'	'Rakhine'	'Sagaing'	'Shan'	'Tanintharyi'	'Yangon'};

result_dir = fullfile(script_dir, "data");
ghs_cache_path = fullfile(result_dir, "ghs_wup_city_accessibility_overlay.mat");

city_access = load_or_build_ghs_wup_city_access_overlay( ...
    ghs_cache_path, "", "", "");

load(fullfile(result_dir,"gid1_accessibiity_results_withbase.mat"),...
                "gid1_unacc_injury_60_post", ...
                "gid1_unacc_injury_60_init",...
                "gid1_unacc_injury_60_base", ...
                "gid1_unacc_injury_60_base_init");

gid1_unacc_injury_60_post = squeeze(gid1_unacc_injury_60_post(1,:,:));
gid1_unacc_injury_60_base = squeeze(gid1_unacc_injury_60_base(1,:,:));
gid1_unacc_injury_60_base_init = squeeze(gid1_unacc_injury_60_base_init(1,:,:));

gid0_unacc_injury_60_post_2025 =  sum(gid1_unacc_injury_60_post,1);
gid0_unacc_injury_60_init_2025 =  sum(gid1_unacc_injury_60_init,1);
gid0_unacc_injury_60_base_2025 =  sum(gid1_unacc_injury_60_base,1);
gid0_unacc_injury_60_base_init_2025 =  sum(gid1_unacc_injury_60_base_init,1);


gid0_unacc_injury_60 = [gid0_unacc_injury_60_post_2025;
            gid0_unacc_injury_60_init_2025;
            gid0_unacc_injury_60_base_2025;
            gid0_unacc_injury_60_base_init_2025;];
%
% OUT_impact = plot_four_pi_bars(gid0_unacc_injury_60, 'injuries with t_h>1h');
% xlim([0.5,4.5]);


%% First panel group

[~, ord] = sort(median(gid1_unacc_injury_60_post,  2,'omitnan'),'descend');

fig = figure('Color','w');
ax  = axes(fig); hold(ax,'on');

% ---------- medians per region
median_unacc  = [median(gid1_unacc_injury_60_post,  2,'omitnan'),...
                median(gid1_unacc_injury_60_init,  2,'omitnan'),...
                median(gid1_unacc_injury_60_base,  2,'omitnan'),...
                median(gid1_unacc_injury_60_base_init,  2,'omitnan'),];
x_lables = {'C-D','C-I','U-D','U-I'};
% x_lables = {'Impaired','Intact','Impaired','Intact'};

OUT = plot_unacc_injury_stacked_nature(median_unacc, ...
    city_names, ord, 'ShowTitle', false,...
    'labels',x_lables, ...
    'TotalValues', median(gid0_unacc_injury_60, 2, 'omitnan'), ...
    'TopLabelCount', 3);

ax.FontName   = 'Helvetica';
ax.FontSize   = 8;
ax.LineWidth  = 0.75;
ax.TickDir    = 'out';
xlim([0.5,4.5])

plot_city_accessibility_change_scatter( ...
    city_access.event60_def, city_access.event60_cali, ...
    city_access.names, ...
    'Unconstrained event t_h > 1 h injuries', ...
    'Constrained event t_h > 1 h injuries', ...
    'd', ...
    'Fig3d_city_access_scatter', ...
    []);

%%
load(fullfile(result_dir,"risk_gid0_gid1_acc_results.mat"), ...
    "GID1_sum");

gid1_unacc_injury_60_post_risk = squeeze(GID1_sum.UnaccInj60_post(1,:,:));
gid1_unacc_injury_60_init_risk = GID1_sum.UnaccInj60_init;
gid1_unacc_injury_60_base_risk = squeeze(GID1_sum.UnaccInj60_base(1,:,:));
gid1_unacc_injury_60_base_init_risk = GID1_sum.UnaccInj60_base_init;

gid0_unacc_injury_60_post_risk =  sum(gid1_unacc_injury_60_post_risk,1);
gid0_unacc_injury_60_init_risk =  sum(gid1_unacc_injury_60_init_risk,1);
gid0_unacc_injury_60_base_risk =  sum(gid1_unacc_injury_60_base_risk,1);
gid0_unacc_injury_60_base_init_risk =  sum(gid1_unacc_injury_60_base_init_risk,1);

gid0_unacc_injury_60_risk = [gid0_unacc_injury_60_post_risk;
            gid0_unacc_injury_60_init_risk;
            gid0_unacc_injury_60_base_risk;
            gid0_unacc_injury_60_base_init_risk;];

% OUT_risk = plot_four_pi_bars(gid0_unacc_injury_60_risk, 'AA injuries with t_h>1h');
% xlim([0.5,4.5])


%% Second panel group
[~, ord] = sort(median(gid1_unacc_injury_60_post,  2,'omitnan'),'descend');

fig = figure('Color','w');
ax  = axes(fig); hold(ax,'on');

% ---------- medians per region
median_unacc  = [median(gid1_unacc_injury_60_post_risk,  2,'omitnan'),...
                median(gid1_unacc_injury_60_init_risk,  2,'omitnan'),...
                median(gid1_unacc_injury_60_base_risk,  2,'omitnan'),...
                median(gid1_unacc_injury_60_base_init_risk,  2,'omitnan')];
x_lables = {'C-D','C-I','U-D','U-I'};
% x_lables = {'Impaired','Intact','Impaired','Intact'};

OUT = plot_unacc_injury_stacked_nature(median_unacc, ...
    city_names, ord, 'ShowTitle', false,...
    'labels',x_lables, ...
    'TotalValues', median(gid0_unacc_injury_60_risk, 2, 'omitnan'), ...
    'TopLabelCount', 3);

ax.FontName   = 'Helvetica';
ax.FontSize   = 8;
ax.LineWidth  = 0.75;
ax.TickDir    = 'out';
xlim([0.5,4.5])

plot_city_accessibility_change_scatter( ...
    city_access.risk60_def_median, city_access.risk60_cali_median, ...
    city_access.names, ...
    'Unconstrained annual t_h > 1 h injuries', ...
    'Constrained annual t_h > 1 h injuries', ...
    'e', ...
    'Fig3e_city_access_scatter', ...
    [0 1 3 10]);

%% Third panel group

load(fullfile(result_dir,"all_cell_risk_results_accessibility.mat"),'all_cell_unacc_injury_10_post',...
    'all_cell_unacc_injury_30_post','all_cell_unacc_injury_60_post');

load(fullfile(result_dir,"all_cell_risk_results_accessibility_base.mat"),'all_cell_unacc_injury_10_base',...
    'all_cell_unacc_injury_30_base','all_cell_unacc_injury_60_base', ...
    'cell_informs_uni','all_cell_loss_post');

[gmf_data,gmf_R] = readgeoraster(fullfile(result_dir,"Myanmar_wc_wgs84.tif"));
wealth_values = get_value_from_tif(double(cell_informs_uni(:,[2,3])),gmf_data,gmf_R);


plot_unacc_injury_back2back_grouped_swapped( ...
    wealth_values, ...
    all_cell_unacc_injury_10_base, all_cell_unacc_injury_10_post, ...
    all_cell_unacc_injury_30_base, all_cell_unacc_injury_30_post, ...
    all_cell_unacc_injury_60_base, all_cell_unacc_injury_60_post, ...
    'TierLabels',{'poor','middle','rich'}, 'ThresholdLabels',{'10','30','60'},'UseShare', false);


%% Functions

function OUT = plot_unacc_injury_stacked_nature( ...
    MED, city_names, ord, varargin)
% Nature-style stacked shares of inaccessible injured population.
% - Regions are sorted by their share in IMPAIRED 60 min (median-based).
% - Six stacked columns: Intact 10/30/60, Impaired 10/30/60.
% - Consistent, colorblind-safe palette; minimal, clean styling.
%
% Inputs: each 15x1500 or 1500x15 (rows=regions, cols=draws).
%
% Name-Value:
%   'FontSize'   (default 9)
%   'Colors'     (15x3 RGB; default = Tableau-15 palette below)
%   'ShowTitle'  (true/false; default false)
%   'Title'      (string; used if ShowTitle=true)

ip = inputParser;
ip.addParameter('FontSize',8,@(x)isnumeric(x)&&isscalar(x));
ip.addParameter('Colors',[],@(c)isempty(c)||(isnumeric(c)&&size(c,2)==3));
ip.addParameter('ShowTitle',false,@islogical);
ip.addParameter('Title','Inaccessible injured population - regional shares (median-based)',@(s)ischar(s)||isstring(s));
ip.addParameter('labels','',@(s)iscell(s)||iscellstr(s));
ip.addParameter('TotalValues',[],@(x)isempty(x)||(isnumeric(x)&&isvector(x)));
ip.addParameter('TopLabelCount',3,@(x)isnumeric(x)&&isscalar(x)&&x>=0);


ip.parse(varargin{:});
opt = ip.Results;

% % ---------- ensure orientation (15 rows)
% imp10  = fixrows(imp10); 
% 
% 
% 
% % order bars: Intact 10/30/60, then Impaired 10/30/60
% MED = [m_imp10]; % 15 x 6

% ---------- convert to shares (%) within each bar
PCT = zeros(size(MED));
for j = 1:size(MED,2)
    s = sum(MED(:,j),'omitnan');
    PCT(:,j) = 100 * (MED(:,j) / max(s, eps));
end

% ---------- sort regions by Impaired 60 share (descending)
PCT  = PCT(ord,:);
MED  = MED(ord,:);
if ~isempty(city_names)
    city_names = city_names(:);
    city_names = city_names(ord);
else
    city_names = arrayfun(@(k)sprintf('Region %d',k),1:15,'uni',0).';
end

% ---------- palette (15 distinct, color-blind friendly; Tableau 20 subset)
if isempty(opt.Colors)
    hex = [ ...
        "4E79A7","F28E2B","E15759","76B7B2","59A14F", ...
        "EDC948","B07AA1","FF9DA7","9C755F","BAB0AB", ...
        "1F77B4","2CA02C","D62728","9467BD","17BECF"];
    C = hex2rgb(hex);
else
    C = opt.Colors;
    assert(size(C,1)>=15,'Colors must be 15x3 or more.');
    C = C(1:15,:);
end

% % ---------- plot (Nature-ish styling)


hb = bar(PCT.', 'stacked', 'BarWidth', 0.78);
for k = 1:numel(hb) % one series per region (after transpose)
    hb(k).FaceColor = C(k,:);
    hb(k).EdgeColor = 'none';
end

% axes/labels
ylim([0 100]); yticks(0:20:100);
ylabel('Share of national inaccessible injuries (%)');
xticks(1:numel(opt.labels)); xticklabels(opt.labels);
box 'off'
grid 'off'

if ~isempty(opt.TotalValues)
    total_vals = double(opt.TotalValues(:));
    assert(numel(total_vals) == size(PCT, 2), 'TotalValues length must match number of bars.');
    for j = 1:numel(total_vals)
        text(j, 101.2, format_thousands(total_vals(j)), ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'bottom', ...
            'FontName', 'Helvetica', ...
            'FontSize', opt.FontSize, ...
            'Color', [0.12 0.12 0.12], ...
            'Clipping', 'off');
    end
end

n_lab = min(size(PCT,1), round(opt.TopLabelCount));
if n_lab > 0
    cum_pct = cumsum(PCT, 1);
    for j = 1:size(PCT, 2)
        [~, ord_bar] = sort(PCT(:, j), 'descend', 'MissingPlacement', 'last');
        top_idx_bar = ord_bar(1:n_lab);
        for ii = 1:numel(top_idx_bar)
            k = top_idx_bar(ii);
            seg = PCT(k, j);
            if ~isfinite(seg) || seg <= 0
                continue
            end
            y_mid = cum_pct(k, j) - seg/2;
            text(j, y_mid, sprintf('%.0f%%', seg), ...
                'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'middle', ...
                'FontName', 'Helvetica', ...
                'FontSize', opt.FontSize, ...
                'FontWeight', 'bold', ...
                'Color', choose_contrast_color(C(k,:)), ...
                'Clipping', 'on');
        end
    end
end

% % group divider and caption
% xline(3.5,'--','Color',[0 0 0],'LineWidth',0.6);
% text(2,102,'Intact','HorizontalAlignment','center','VerticalAlignment','bottom','FontName','Helvetica','FontSize',opt.FontSize);
% text(5,102,'Impaired','HorizontalAlignment','center','VerticalAlignment','bottom','FontName','Helvetica','FontSize',opt.FontSize);

% legend (sorted by Impaired 60 share)
% lg = legend(hb, city_names, 'Location','southoutside', 'NumColumns',2);
% lg.Box = 'off';
% lg.Title.String = 'Regions';

% tidy limits
% xlim([0.4 6.6]);

% ---------- outputs
OUT = struct();
OUT.pct       = PCT;          % 15 x 6 shares (%), sorted by impaired-60
OUT.median    = MED;          % 15 x 6 medians, same order
OUT.order     = ord;          % indices applied to original region order
OUT.colors    = C;            % 15 x 3 RGB used
OUT.bar       = hb;
OUT.labels    = opt.labels;
OUT.total_values = opt.TotalValues;

end

% ---------- helpers
function A = fixrows(A)
    if size(A,1)==15, return; end
    if size(A,2)==15, A = A.'; return; end
    error('Each input must be 15xM or Mx15.');
end

function txt_color = choose_contrast_color(rgb)
rgb = double(rgb(:)).';
lum = 0.2126 * rgb(1) + 0.7152 * rgb(2) + 0.0722 * rgb(3);
if lum < 0.58
    txt_color = [1 1 1];
else
    txt_color = [0.15 0.15 0.15];
end
end

function s = format_thousands(x)
x = round(double(x));
if ~isfinite(x)
    s = "NA";
    return
end
neg = x < 0;
s = sprintf('%.0f', abs(x));
s = fliplr(regexprep(fliplr(s), '(\d{3})(?=\d)', '$1,'));
if neg
    s = ['-' s];
end
end

function v_up = nice_axis_limit(v)
v = double(v);
if ~isfinite(v) || v <= 0
    v_up = 1;
    return
end
steps = [1 1.2 1.5 2 2.5 3 4 5 6 8 10];
p = 10^floor(log10(v));
f = v / p;
k = find(f <= steps, 1, 'first');
if isempty(k)
    v_up = 10 * p;
else
    v_up = steps(k) * p;
end
end

function RGB = hex2rgb(hexStr)
    if isstring(hexStr), hexStr = cellstr(hexStr); end
    n = numel(hexStr); RGB = zeros(n,3);
    for i = 1:n
        h = char(hexStr{i});
        RGB(i,:) = [hex2dec(h(1:2)), hex2dec(h(3:4)), hex2dec(h(5:6))] / 255;
    end
end


function OUT = plot_four_pi_bars(samples4xN, yLabelStr)
%PLOT_FOUR_PI_BARS  Bar plot of medians with 95% PI error bars.
%
%   samples4xN : [4 × N] matrix; each row is the results of one series across N simulations
%   yLabelStr  : y-axis label string
%
%   Draw four vertical bars:
%       - bar height = median
%       - error bars = 2.5% and 97.5% percentiles (95% prediction interval, PI)
%   Keep only the y-axis label and ticks; remove everything else
%   (no x-axis ticks, no title, no legend).

    if size(samples4xN,1) ~= 4
        error('Input must be a 4×N matrix.');
    end
    if nargin < 2
        yLabelStr = '';
    end

    % Median & 95% PI
    med = median(samples4xN, 2, 'omitnan');            % 4×1
    prc = prctile(samples4xN.', [2.5 97.5]);           % 2×4 (computed along columns)
    lo  = prc(1,:).';                                  % 4×1
    hi  = prc(2,:).';                                  % 4×1
    errLo = med - lo;
    errHi = hi  - med;

    OUT.med = med;
    OUT.lo = lo;
    OUT.hi = hi;

    % Colours: to avoid clashing with your provided hex colours, use a new set of soft colours
    colors = [ ...
        200 200 200;   % #8DD3C7
        200 200 200;   % #FFFFB3
        200 200 200;   % #BEBADA
        200 200 200];  % #FB8072
    colors = colors / 255;

    % Plot
    figure; hold on;
    x = 1:4;

    b = bar(x, med, 'BarWidth', 0.78);
    b.FaceColor = 'flat';
    for i = 1:4
        b.CData(i,:) = colors(i,:);
    end

    % Error bars (95% PI)
    errorbar(x, med, errLo, errHi, ...
        'k', 'LineStyle', 'none', ...
        'CapSize', 3, 'LineWidth', 1);

    % Keep only the y-axis; remove the rest
    xlim([0.5 4.5]);
    set(gca, ...
        'XTick', [], ...          % do not show x-axis ticks
        'XColor', 'none', ...     % do not draw the x-axis
        'Box', 'off', ...         % remove top and right borders
        'TickDir', 'out', ...
        'LineWidth', 0.75, ...
        'FontName', 'Arial', ...
        'FontSize', 8);

    ylabel(yLabelStr);

    hold off;
end


function fig = plot_unacc_injury_back2back_grouped_swapped( ...
    wealth_values, ...
    u10_base, u10_post, ...
    u30_base, u30_post, ...
    u60_base, u60_post, varargin)

% Back-to-back (top/bottom) grouped bar chart (not stacked) — groups swapped
% x-axis: 10/30/60 minutes (group categories)
% Each group has 3 bars: poor / middle / rich
% Top (positive): calibrated / post
% Bottom (negative): default / base
%
% By default, plots "share": under each threshold + model, poor+middle+rich = 100%

p = inputParser;
addParameter(p,'TierOrder',[1 2 3]);
addParameter(p,'TierLabels',{'poor','middle','rich'});
addParameter(p,'ThresholdLabels',{'10','30','60'});   % x-axis tick labels
addParameter(p,'YLabel','AA injuries with t_h>threshold');
addParameter(p,'UseShare',true); % true = share; false = absolute value
parse(p,varargin{:});

tiers   = p.Results.TierOrder(:)';
tlabels = p.Results.TierLabels;
thrLabs = p.Results.ThresholdLabels;

% --- Vectorise and clean ---
w  = wealth_values(:);
u10b = u10_base(:); u10p = u10_post(:);
u30b = u30_base(:); u30p = u30_post(:);
u60b = u60_base(:); u60p = u60_post(:);

valid = isfinite(w) & isfinite(u10b) & isfinite(u10p) & ...
        isfinite(u30b) & isfinite(u30p) & isfinite(u60b) & isfinite(u60p);

w   = w(valid);
u10b = u10b(valid); u10p = u10p(valid);
u30b = u30b(valid); u30p = u30p(valid);
u60b = u60b(valid); u60p = u60p(valid);

% --- Compute first: rows = poor/middle/rich, columns = 10/30/60 (same as original) ---
S_post = zeros(numel(tiers), 3);
S_base = zeros(numel(tiers), 3);

postSeries = {u10p, u30p, u60p};
baseSeries = {u10b, u30b, u60b};

for j = 1:3
    sp = postSeries{j};
    sb = baseSeries{j};

    if p.Results.UseShare
        denP = max(sum(sp,'omitnan'), eps);
        denB = max(sum(sb,'omitnan'), eps);
    else
        denP = 1; denB = 1;
    end

    for i = 1:numel(tiers)
        ti = tiers(i);
        S_post(i,j) = sum(sp(w==ti),'omitnan') / denP;
        S_base(i,j) = sum(sb(w==ti),'omitnan') / denB;
    end
end

% --- Swap grouping: rows = 10/30/60, columns = poor/middle/rich, so grouped bar uses x=threshold ---
if p.Results.UseShare
    Ypos =  100 * (S_post');    % 3x3 (threshold x poor/middle/rich)
    Yneg = -100 * (S_base');    % 3x3
else
    Ypos =  (S_post');
    Yneg = -(S_base');
end

% --- Plot: x = thresholds, within-group = poor/middle/rich (back-to-back) ---
fig = figure('Color','w');
ax = axes(fig); hold(ax,'on');

x = 1:3;

hPos = bar(ax, x, Ypos, 'grouped', 'BarWidth', 0.78);
hNeg = bar(ax, x, Yneg, 'grouped', 'BarWidth', 0.78);

% Colours correspond to poor/middle/rich (legend too)
cols = [ ...
    0.55 0.10 0.10;   % poor
    0.85 0.35 0.10;   % middle
    0.10 0.25 0.70];  % rich

for i = 1:3
    hPos(i).FaceColor = cols(i,:);
    hPos(i).EdgeColor = 'none';

    hNeg(i).FaceColor = cols(i,:);
    hNeg(i).EdgeColor = 'none';
    hNeg(i).FaceAlpha = 0.35;  % default is shown lighter
end

yline(ax, 0, 'k-', 'LineWidth', 1.2);

set(ax,'XTick',x,'XTickLabel',thrLabs);
xlabel(ax,'threshold (minutes)');
ylabel(ax, p.Results.YLabel);

box(ax,'off');
ax.YGrid = 'off';
ax.XGrid = 'off';

% Use a tighter, symmetric y-range based on plotted values.
max_abs = max(abs([Ypos(:); Yneg(:)]), [], 'omitnan');
if ~isfinite(max_abs) || max_abs <= 0
    max_abs = 1;
end
y_lim = nice_axis_limit(max_abs * 1.12);
ylim(ax, [-y_lim, y_lim]);

% Show absolute values on y-axis (mirrored top/bottom is clearer)
yt = yticks(ax);
yticklabels(ax, compose('%g', abs(yt)));

leg_labels = { ...
    ['C ' char(tlabels{1})], ['C ' char(tlabels{2})], ['C ' char(tlabels{3})], ...
    ['U ' char(tlabels{1})], ['U ' char(tlabels{2})], ['U ' char(tlabels{3})] ...
    };
legend(ax, [hPos(1), hPos(2), hPos(3), hNeg(1), hNeg(2), hNeg(3)], leg_labels, ...
    'Location','northoutside', ...
    'Orientation','horizontal', ...
    'NumColumns',3, ...
    'Box','off');

% Annotate top/bottom meaning
xl = xlim(ax); yl = ylim(ax);
text(ax, xl(2), yl(2)*0.85, 'calibrated', 'HorizontalAlignment','right');
text(ax, xl(2), yl(1)*0.85, 'default',    'HorizontalAlignment','right');

end

function city_access = load_or_build_ghs_wup_city_access_overlay(cache_path, lookup_path, impacts_root, risk_root)
cache_version_expected = 2;
risk_investigation_years = 1000;

if isfile(cache_path)
    S = load(cache_path, "city_access");
    city_access = S.city_access;
    if isstruct(city_access) ...
            && isfield(city_access, "cache_version") ...
            && isequal(city_access.cache_version, cache_version_expected) ...
            && isfield(city_access, "risk_investigation_years") ...
            && isequal(city_access.risk_investigation_years, risk_investigation_years)
        return
    end
end

if ~isfile(lookup_path)
    error('Missing GHS-WUP building lookup: %s', lookup_path);
end
if ~isfolder(impacts_root)
    error('Missing impacts root: %s', impacts_root);
end
if ~isfolder(risk_root)
    error('Missing risk root: %s', risk_root);
end

Slookup = load(lookup_path, "lookup");
lookup = Slookup.lookup;
n_uc = double(lookup.n_uc);
region_ids = double(lookup.region_ids(:));
region_offsets = double(lookup.region_offsets);

event60_def = zeros(n_uc, 1);
event60_cali = zeros(n_uc, 1);
risk60_def = [];
risk60_cali = [];

for i = 1:numel(region_ids)
    region_id = region_ids(i);
    idx_local = region_offsets(i,1):region_offsets(i,2);
    uc_local = double(lookup.building_to_uc_id(idx_local));
    n_build = numel(idx_local);

    impacts_file = fullfile(impacts_root, sprintf("extended_20_building_acc_ID%d.mat", region_id));
    risk_file = fullfile(risk_root, sprintf("extended_20_building_acc_ID%d.mat", region_id));
    if ~isfile(impacts_file)
        error('Missing impacts file: %s', impacts_file);
    end
    if ~isfile(risk_file)
        error('Missing risk file: %s', risk_file);
    end

    Simp = load(impacts_file, "total_injuries_60_base", "total_injuries_60_post");
    Xdef_evt = coerce_building_by_draw(Simp.total_injuries_60_base, n_build);
    Xcali_evt = coerce_building_by_draw(Simp.total_injuries_60_post, n_build);
    event60_def = event60_def + aggregate_building_metric_to_uc(Xdef_evt, uc_local, n_uc);
    event60_cali = event60_cali + aggregate_building_metric_to_uc(Xcali_evt, uc_local, n_uc);

    Srisk = load(risk_file, "total_injuries_60_base", "total_injuries_60_post");
    % Risk-side building accessibility files store totals accumulated over the
    % 1000-year investigation period. Convert them to annual-average values
    % before aggregating to GHS-WUP urban centres.
    Xdef_risk = coerce_building_by_draw(Srisk.total_injuries_60_base, n_build) ./ risk_investigation_years;
    Xcali_risk = coerce_building_by_draw(Srisk.total_injuries_60_post, n_build) ./ risk_investigation_years;
    risk_def_local = aggregate_building_metric_to_uc(Xdef_risk, uc_local, n_uc);
    risk_cali_local = aggregate_building_metric_to_uc(Xcali_risk, uc_local, n_uc);
    if isempty(risk60_def)
        risk60_def = zeros(n_uc, size(risk_def_local, 2));
        risk60_cali = zeros(n_uc, size(risk_cali_local, 2));
    end
    risk60_def = risk60_def + risk_def_local;
    risk60_cali = risk60_cali + risk_cali_local;
end

city_access = struct();
city_access.names = string(lookup.uc_names(:));
city_access.names_labeled = string(lookup.uc_names(:)) + " [" + string(lookup.uc_wup_index(:)) + "]";
city_access.wup_index = double(lookup.uc_wup_index(:));
city_access.pop_2025 = double(lookup.uc_pop_2025(:));
city_access.cache_version = cache_version_expected;
city_access.risk_investigation_years = risk_investigation_years;
city_access.event60_def = event60_def(:);
city_access.event60_cali = event60_cali(:);
city_access.risk60_def_median = median(risk60_def, 2, "omitnan");
city_access.risk60_cali_median = median(risk60_cali, 2, "omitnan");
city_access.risk60_def_all = risk60_def;
city_access.risk60_cali_all = risk60_cali;

save(cache_path, "city_access", "-v7.3");
end

function X = coerce_building_by_draw(X, n_build)
X = double(X);
if isvector(X)
    if numel(X) ~= n_build
        error('Unexpected vector length %d; expected %d buildings.', numel(X), n_build);
    end
    X = X(:);
    return
end
if size(X,1) == n_build
    return
end
if size(X,2) == n_build
    X = X.';
    return
end
error('Unexpected building-metric array size [%d %d] for %d buildings.', size(X,1), size(X,2), n_build);
end

function out = aggregate_building_metric_to_uc(X, uc_local, n_uc)
valid = uc_local > 0;
uid = uc_local(valid);
Xv = double(X(valid, :));
out = zeros(n_uc, size(Xv, 2));
for j = 1:size(Xv, 2)
    out(:, j) = accumarray(uid, Xv(:, j), [n_uc 1], @sum, 0);
end
if size(out, 2) == 1
    out = out(:,1);
end
end

function plot_city_accessibility_change_scatter(values_def, values_cali, names, x_label, y_label, panel_letter, fig_name, tick_raw_override)
values_def = double(values_def(:));
values_cali = double(values_cali(:));
names = string(names(:));
top_n_cities = 10;

valid = isfinite(values_def) & isfinite(values_cali) & values_def >= 0 & values_cali >= 0;
top_def = top_n_mask_nonnegative(values_def, top_n_cities);
top_cali = top_n_mask_nonnegative(values_cali, top_n_cities);

entered = valid & ~top_def & top_cali;
exited = valid & top_def & ~top_cali;
top_both = valid & top_def & top_cali;
other = valid & ~(entered | exited | top_both);

x = log1p(values_def);
y = log1p(values_cali);

fig = figure('Color','w','Position',[160 160 560 500], 'Name', char(fig_name)); %#ok<NASGU>
ax = axes('Position',[0.17 0.15 0.78 0.78]); hold(ax,'on');

hOther = scatter(x(other), y(other), 22, [0.72 0.72 0.72], 'filled', ...
    'MarkerFaceAlpha', 0.80, 'HandleVisibility', 'off');
hTopBoth = scatter(x(top_both), y(top_both), 28, [0.25 0.25 0.25], 'filled', ...
    'MarkerFaceAlpha', 0.95, 'DisplayName', 'In both');
hExited = scatter(x(exited), y(exited), 38, [0.00 0.45 0.74], 'filled', ...
    'MarkerFaceAlpha', 0.95, 'DisplayName', 'Only in unconstrained');
hEntered = scatter(x(entered), y(entered), 38, [0.85 0.33 0.10], 'filled', ...
    'MarkerFaceAlpha', 0.95, 'DisplayName', 'Only in constrained');

xy_max = max([x(valid); y(valid)]);
plot([0 xy_max], [0 xy_max], '--', 'Color', [0.20 0.20 0.20], ...
    'LineWidth', 1.1, 'HandleVisibility', 'off');

label_idx = pick_top_constrained_indices(values_cali, valid, 3);

dx = max(xy_max * 0.012, 0.04);
dy = max(xy_max * 0.012, 0.04);
for k = reshape(find(label_idx), 1, [])
    text(x(k) + dx, y(k) + dy, names(k), ...
        'FontSize', 8, 'Interpreter', 'none', ...
        'Color', [0.10 0.10 0.10], 'BackgroundColor', 'w', 'Margin', 0.2);
end

apply_log1p_ticks(ax, max([values_def(valid); values_cali(valid)]), tick_raw_override);
axis(ax, 'square');
xlim([0 max(xy_max * 1.03, 1)]);
ylim([0 max(xy_max * 1.03, 1)]);
grid(ax, 'off');
ax.XGrid = 'off';
ax.YGrid = 'off';
ax.XMinorGrid = 'off';
ax.YMinorGrid = 'off';
box(ax, 'on');
set(ax, 'FontName', 'Helvetica', 'FontSize', 9, 'LineWidth', 0.75);
xlabel(x_label);
ylabel(y_label);
title(panel_letter, 'FontWeight', 'bold');
lg = legend([hTopBoth, hEntered, hExited], 'Location', 'northwest');
lg.Title.String = sprintf('Top %d cities', top_n_cities);
lg.FontSize = 8;
end

function mask = top_n_mask_nonnegative(values, n_top)
values = double(values(:));
valid = isfinite(values) & values >= 0;
mask = false(size(values));
if ~any(valid)
    return
end

n_keep = min(max(1, round(n_top)), nnz(valid));
[~, ord] = sort(values(valid), 'descend');
idx_valid = find(valid);
mask(idx_valid(ord(1:n_keep))) = true;
end

function label_idx = pick_top_constrained_indices(values_cali, valid, n_top_cali)
values_cali = double(values_cali(:));
valid_idx = find(valid);
[~, ord_cali] = sort(values_cali(valid), 'descend');
label_idx = false(size(values_cali));
pick = valid_idx(ord_cali(1:min(n_top_cali, numel(ord_cali))));
label_idx(unique(pick)) = true;
end

function apply_log1p_ticks(ax, max_raw, tick_raw_override)
if nargin >= 3 && ~isempty(tick_raw_override)
    tick_raw = unique(max(0, double(tick_raw_override(:).')), 'stable');
else
    tick_raw = [0 1 3 10 30 100 300 1000 3000 1e4 3e4 1e5 3e5 1e6];
    tick_raw = tick_raw(tick_raw <= max(max_raw, 1) * 1.05);
    if isempty(tick_raw) || tick_raw(end) < max_raw * 0.85
        tick_raw = [tick_raw max_raw];
    end
    tick_raw = unique(max(0, round(tick_raw, 6)), 'stable');
end
tick_pos = log1p(tick_raw);
set(ax, 'XTick', tick_pos, 'YTick', tick_pos, ...
    'XTickLabel', compose('%g', tick_raw), ...
    'YTickLabel', compose('%g', tick_raw));
end
