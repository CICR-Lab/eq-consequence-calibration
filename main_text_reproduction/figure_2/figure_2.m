%% Figure 2
% Session state is managed by the package entrypoints.

script_dir = fileparts(mfilename("fullpath"));
result_dir = fullfile(script_dir, "data");
output_dir = fullfile(script_dir, "outputs");
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end
addpath(fullfile(fileparts(script_dir), "utils"));

city_ids = 1:15;
city_names = {'Ayeyarwady'	'Bago'	'Chin'	'Kachin'	'Kayah'	'Kayin'	'Magway'	'Mandalay'	'Mon'	'Naypyitaw'	'Rakhine'	'Sagaing'	'Shan'	'Tanintharyi'	'Yangon'};
cities_shp = shaperead(fullfile(result_dir,"MMR-1.shp"));
gids_num = cellfun(@(x) sscanf(x, 'MMR.%d_1'), {cities_shp.GID_1});

for ci = 1:15
    GID_code = city_ids(ci);
    city_shps(ci) = cities_shp(gids_num==GID_code);
end

load(fullfile(result_dir,"all_cell_risk_results.mat"), ...
    "all_cell_loss_post","all_cell_fatality_post", ...
    "cell_informs_uni","all_cell_loss_base","all_cell_fatality_base")

load(fullfile(result_dir,"gid1_risk.mat"),"GID1_sum");
GID1_post_AAL = GID1_sum.Build_Loss_post;
GID1_post_AAF = GID1_sum.Fatality_post;

ghs_shp_path = fullfile(result_dir, "GHS_WUP_MTUC_MT_GLOBE_R2025A_v1_1_MMR_2025_with_WUP2025_pop.shp");
ghs_lookup_path = fullfile(result_dir, "ghs_wup_building_lookup.mat");
grid_risk_path = fullfile(result_dir, "all_cell_risk_results.mat");
city_risk = load_ghs_wup_city_risk_overlay(ghs_shp_path, ghs_lookup_path, grid_risk_path);

% panel group 1
out_AAF = plot_fig3_grid_plus_regions( ...
    cell_informs_uni, ...
    all_cell_fatality_post, ...
    GID1_post_AAF, ...
    city_shps, ...
    city_names, ...
    'Units','', ...
    'CellPercentileCuts',[1 5 10 25], ...              % your custom bands
    'RegionValueEdges',[0 1 2 5 10 Inf], ...  % exact edges (5 classes)
    'RegionSizeRange',[22 92], 'RegionScale',0.82, ...
    'CellEdgeColor','none', 'CellEdgeWidth',0, ...
    'AdminEdgeColor',[0.15 0.15 0.15], 'AdminLineWidth',0.45, ...
    'RegionMarkerEdgeColor',[0.45 0.45 0.45], 'RegionMarkerLineWidth',0.55, ...
    'OverlayFilled',true, ...
    'OverlayFaceColor',[0.96 0.86 0.60], ...
    'OverlayFaceAlpha',0.72, ...
    'OverlayTopFaceAlpha',0.76, ...
    'OverlayEdgeColor',[0.44 0.34 0.20], ...
    'OverlayEdgeAlpha',0.86, ...
    'OverlayTopEdgeColor',[0.16 0.12 0.07], ...
    'OverlayTopEdgeAlpha',0.96, ...
    'OverlayTopLineWidth',1.30, ...
    'OverlayLon',city_risk.lon, 'OverlayLat',city_risk.lat, ...
    'OverlayNames',city_risk.names, ...
    'OverlayValues',city_risk.aaf_cal, ...
    'OverlayValueEdges',city_risk.aaf_rank_edges, ...
    'OverlayLegendDescending',true, ...
    'OverlayTopLabelCount',3, ...
    'OverlayShowLabels',false, ...
    'FigTitle','Fig. 2a - Estimated AAF');
savefig(out_AAF.figure_handle, fullfile(output_dir, "fig2a_constrained_aaf.fig"));
exportgraphics(out_AAF.figure_handle, fullfile(output_dir, "fig2a_constrained_aaf.png"), "Resolution", 300);
plot_city_risk_change_scatter( ...
    city_risk.aaf_def, city_risk.aaf_cal, city_risk.names, ...
    city_risk.aaf_top_def, city_risk.aaf_top_cali, ...
    'AAF', 'F', 'Fig. 2a city-scale AAF change');


% panel group 2
out_AAL = plot_fig3_grid_plus_regions( ...
    cell_informs_uni, ...
    all_cell_loss_post, ...
    GID1_post_AAL, ...
    city_shps, ...
    city_names, ...
    'Units','', ...
    'CellPercentileCuts',[1 5 10 25], ...              % your custom bands
    'RegionValueEdges',[0 1.0e+05 1.0e+06 1.0e+07 5.0e+07 Inf], ...  % exact edges (5 classes)
    'RegionSizeRange',[22 92], 'RegionScale',0.82, ...
    'CellEdgeColor','none', 'CellEdgeWidth',0, ...
    'AdminEdgeColor',[0.15 0.15 0.15], 'AdminLineWidth',0.45, ...
    'RegionMarkerEdgeColor',[0.45 0.45 0.45], 'RegionMarkerLineWidth',0.55, ...
    'OverlayFilled',true, ...
    'OverlayFaceColor',[0.96 0.86 0.60], ...
    'OverlayFaceAlpha',0.72, ...
    'OverlayTopFaceAlpha',0.76, ...
    'OverlayEdgeColor',[0.44 0.34 0.20], ...
    'OverlayEdgeAlpha',0.86, ...
    'OverlayTopEdgeColor',[0.16 0.12 0.07], ...
    'OverlayTopEdgeAlpha',0.96, ...
    'OverlayTopLineWidth',1.30, ...
    'OverlayLon',city_risk.lon, 'OverlayLat',city_risk.lat, ...
    'OverlayNames',city_risk.names, ...
    'OverlayValues',city_risk.aal_cal, ...
    'OverlayValueEdges',city_risk.aal_rank_edges, ...
    'OverlayLegendDescending',true, ...
    'OverlayTopLabelCount',3, ...
    'OverlayShowLabels',false, ...
    'FigTitle','Fig. 2b - Estimated AAL');
savefig(out_AAL.figure_handle, fullfile(output_dir, "fig2b_constrained_aal.fig"));
exportgraphics(out_AAL.figure_handle, fullfile(output_dir, "fig2b_constrained_aal.png"), "Resolution", 300);
plot_city_risk_change_scatter( ...
    city_risk.aal_def, city_risk.aal_cal, city_risk.names, ...
    city_risk.aal_top_def, city_risk.aal_top_cali, ...
    'AAL', 'USD', 'Fig. 2b city-scale AAL change');

%% Remaining panels
% 1) Load required data (GEM shapefile) and assemble variables used in the figure

gem_shp_path = fullfile(result_dir,"mmr_gem_risk_map_with_cali_default.shp");
gem_shp = shaperead(gem_shp_path);

gem_data.lon_lat     = [[gem_shp.lon]', [gem_shp.lat]'];
gem_data.losses      = [gem_shp.losses]';
gem_data.fatalities  = [gem_shp.fatalities]';
gem_data.buildings   = [gem_shp.buildings]';
gem_data.area        = [gem_shp.area]';

gem_data.cali_losses    = [gem_shp.loss_sum]';
gem_data.cali_fata      = [gem_shp.fata_sum]';
gem_data.cali_deflosses = [gem_shp.deflos__su]';
gem_data.cali_deffata   = [gem_shp.deffat_sum]';

% 2) Map each point to a region (GID3) and filter out points without a valid region
gid3BoundaryFile = fullfile(result_dir,"MMR-3.shp");
[gid, ~] = map_building_gid(gem_data.lon_lat, gid3BoundaryFile);

has_gid = gid(:,1) > 0;

% Filter all fields so lengths remain consistent
gem_data.losses        = gem_data.losses(has_gid,:);
gem_data.fatalities    = gem_data.fatalities(has_gid,:);
gem_data.buildings     = gem_data.buildings(has_gid,:);
gem_data.area          = gem_data.area(has_gid,:);

gem_data.cali_losses    = gem_data.cali_losses(has_gid,:);
gem_data.cali_fata      = gem_data.cali_fata(has_gid,:);
gem_data.cali_deflosses = gem_data.cali_deflosses(has_gid,:);
gem_data.cali_deffata   = gem_data.cali_deffata(has_gid,:);

gid = gid(has_gid,:);

% 3) Figure: regional share of top 10% hotspots, GEM vs calibrated (fatalities + losses)
city_names = {'Ayeyarwady' 'Bago' 'Chin' 'Kachin' 'Kayah' 'Kayin' 'Magway' ...
              'Mandalay' 'Mon' 'Naypyitaw' 'Rakhine' 'Sagaing' 'Shan' ...
              'Tanintharyi' 'Yangon'};

region_id = double(gid(:,1));
nRegion   = numel(city_names);
N         = numel(gid(:,1));

topFrac = 0.1;
K = round(topFrac * N);

figure;

% (d) Fatalities: GEM vs calibrated
loss_base = gem_data.fatalities;  loss_base(isnan(loss_base)) = 0;   % GEM
loss_post = gem_data.cali_fata;     loss_post(isnan(loss_post)) = 0;   % calibrated pipeline

[~, idx_sorted_base] = sort(loss_base, 'descend');
idx_top_base = idx_sorted_base(1:K);

[~, idx_sorted_post] = sort(loss_post, 'descend');
idx_top_post = idx_sorted_post(1:K);

count_base = accumarray(region_id(idx_top_base), 1, [nRegion 1]);
count_post = accumarray(region_id(idx_top_post), 1, [nRegion 1]);

% Sort regions once (and reuse for the second panel)
[~, sort_idx] = sort(count_base, 'ascend');

subplot(1,2,1); hold on
[share_base_10_aaf, share_post_10_aaf] = plot_region_share_dumbbell( ...
    city_names, count_base, count_post, sort_idx, ...
    'Share of top-1% loss hotspots (%)', ...
    'Regional share of top-1% loss hotspots: GEM vs calibrated');

% (f) Losses: GEM vs calibrated
loss_base = gem_data.losses;  loss_base(isnan(loss_base)) = 0; % GEM
loss_post = gem_data.cali_losses;     loss_post(isnan(loss_post)) = 0; % calibrated pipeline

[~, idx_sorted_base] = sort(loss_base, 'descend');
idx_top_base = idx_sorted_base(1:K);

[~, idx_sorted_post] = sort(loss_post, 'descend');
idx_top_post = idx_sorted_post(1:K);


count_base = accumarray(region_id(idx_top_base), 1, [nRegion 1]);
count_post = accumarray(region_id(idx_top_post), 1, [nRegion 1]);

subplot(1,2,2); hold on
[share_base_10_aal, share_post_10_aal] = plot_region_share_dumbbell( ...
    city_names, count_base, count_post, sort_idx, ...
    'Share of top-1% loss hotspots (%)', ...
    'Regional share of top-1% loss hotspots: GEM vs calibrated');


%% functions

%
function out = plot_fig3_grid_plus_regions(cell_informs_uni, cell_values, region_sims, city_shps, city_names, varargin)
% PLOT_FIG3_GRID_PLUS_REGIONS (discrete classes with user-specified cuts)
% Layer order: base ADM1 fill (light gray) -> grid (discrete) -> ADM1 boundary -> region circles (discrete)
%
% Inputs
%   cell_informs_uni : [N x 3] = [cell_id, lon, lat]
%   cell_values      : [N x 1] median per cell (>=0)
%   region_sims      : [R x M] or [M x R] posterior draws (only median used for classes)
%   city_shps        : 1xR shaperead structs (X=lon, Y=lat)
%   city_names       : 1xR cellstr
%
% Name-Value options
%   'Basemap'            : 'grayland'
%   'BaseColor'          : [0.95 0.95 0.95]
%   'DrawBaseFill'       : true
%   'FigTitle'           : 'Fig. 2 - Estimated impact (2025 event)'
%   'Units'              : ''       % e.g., 'fatalities' | 'USD'
%   'CellMarkerSize'     : 6
%   'AdminEdgeColor'     : [0 0 0]
%   'AdminLineWidth'     : 0.6
%   'ShowLabels'         : true
%   'RegionSizeRange'    : [30 220] % circle area (points^2)
%   'RegionScale'        : 1.0
%   'CellPercentileCuts' : [1 5 10 20]  % top-% cuts (ascending), producing 5 classes
%   'RegionValueEdges'   : []            % exact numeric edges for region medians; e.g., [0 500 2000 5000 Inf]
%   'SaveAs'             : ''
%
% Output
%   out.cell_percentile_cuts : vector of supplied percentile cuts
%   out.cell_value_thresholds: corresponding value thresholds (ascending, complements of cuts)
%   out.region_edges         : final region edges used (ascending, length=K+1)
%   out.region_median        : [R x 1] medians
%   out.centroids            : [R x 2] [lon, lat]

% ---------------- Parse options ----------------
p = inputParser;
addParameter(p,'Basemap','grayland');
addParameter(p,'BaseColor',[0.95 0.95 0.95]);
addParameter(p,'DrawBaseFill',true,@islogical);
addParameter(p,'FigTitle','Fig. 2 - Estimated impact');
addParameter(p,'Units','');
addParameter(p,'CellMarkerSize',6);
addParameter(p,'CellEdgeColor','none');
addParameter(p,'CellEdgeWidth',0,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'AdminEdgeColor',[0 0 0]);
addParameter(p,'AdminLineWidth',0.6,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'ShowLabels',true,@islogical);
addParameter(p,'RegionSizeRange',[30 220]);
addParameter(p,'RegionScale',1.0,@(x)isnumeric(x)&&isscalar(x)&&x>0);
addParameter(p,'RegionMarkerEdgeColor',[0.35 0.35 0.35]);
addParameter(p,'RegionMarkerLineWidth',0.8,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'OverlayLon',[],@(v)isnumeric(v)&&isvector(v));
addParameter(p,'OverlayLat',[],@(v)isnumeric(v)&&isvector(v));
addParameter(p,'OverlayNames',[]);
addParameter(p,'OverlayValues',[],@(v)isnumeric(v)&&isvector(v));
addParameter(p,'OverlayValueEdges',[],@(v)isnumeric(v)&&isvector(v));
addParameter(p,'OverlayTopMask',[],@(v)islogical(v)||isnumeric(v));
addParameter(p,'OverlayShowLabels',false,@islogical);
addParameter(p,'OverlayTopLabelCount',0,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'OverlayLegendLabels',strings(0,1));
addParameter(p,'OverlayLegendDescending',false,@islogical);
addParameter(p,'OverlayFaceColor',[0.47 0.82 0.86],@(v)isnumeric(v)&&numel(v)==3);
addParameter(p,'OverlayFilled',true,@islogical);
addParameter(p,'OverlayFaceAlpha',0.58,@(x)isnumeric(x)&&isscalar(x)&&x>=0&&x<=1);
addParameter(p,'OverlayTopFaceAlpha',0.78,@(x)isnumeric(x)&&isscalar(x)&&x>=0&&x<=1);
addParameter(p,'OverlayEdgeColor',[0.56 0.61 0.64],@(v)isnumeric(v)&&numel(v)==3);
addParameter(p,'OverlayEdgeAlpha',1.0,@(x)isnumeric(x)&&isscalar(x)&&x>=0&&x<=1);
addParameter(p,'OverlayTopEdgeColor',[0.08 0.08 0.08],@(v)isnumeric(v)&&numel(v)==3);
addParameter(p,'OverlayTopEdgeAlpha',1.0,@(x)isnumeric(x)&&isscalar(x)&&x>=0&&x<=1);
addParameter(p,'OverlayTopLineWidth',1.15,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'CellPercentileCuts',[1 5 10 20],@(v)isnumeric(v)&&isvector(v));
addParameter(p,'RegionValueEdges',[],@(v)isnumeric(v)&&isvector(v));
addParameter(p,'SaveAs','');
addParameter(p,'LegendTokenPad',1.6,@(x)isnumeric(x)&&isscalar(x)&&x>0);

parse(p,varargin{:});
opt = p.Results;

% ---------------- Data prep ----------------
lon = cell_informs_uni(:,2);
lat = cell_informs_uni(:,3);
v   = max(cell_values(:),0);
useOverlay = ~isempty(opt.OverlayLon) && ~isempty(opt.OverlayLat) && ~isempty(opt.OverlayValues);

R = numel(city_shps);
cent = nan(R,2);
for i = 1:R
    xi = city_shps(i).X(:); yi = city_shps(i).Y(:);
    m  = ~isnan(xi) & ~isnan(yi);
    cent(i,:) = [mean(xi(m)), mean(yi(m))];   % [lon, lat]
end

if ~useOverlay
    if size(region_sims,1) == numel(city_names), RS = region_sims; else, RS = region_sims.'; end
    medR = median(RS,2,'omitnan');
else
    medR = [];
end

% ---------------- Figure & basemap ----------------
f = figure('Color','w','Position',[80 80 300 840]);
gx = geoaxes('Parent',f); hold(gx,'on');
try geobasemap(gx, string(opt.Basemap)); catch, geobasemap(gx,'grayland'); end
try grid(gx,'on'); catch, grid on; end

% ---------------- BASE FILL (light gray) ----------------
if opt.DrawBaseFill
    try
        polys = geopolyshape.empty;
        for i=1:R, polys(i) = geopolyshape(city_shps(i).Y, city_shps(i).X); end
        hp = geoplot(gx, polys, 'FaceColor', opt.BaseColor, 'EdgeColor', 'none');
        uistack(hp,'bottom');
    catch
        % fallback silently
    end
end

% ---------------- CELLS: discrete classes by percentile cuts ----------------
% Normalize & validate cuts: ascending, within (0,100)
pc = sort(unique(opt.CellPercentileCuts(:)'));
pc = pc(pc>0 & pc<100);
if isempty(pc), pc = [1 5 10 20]; end
% Complement percentiles to quantiles (ascending): e.g., [80 90 95 99]
qpr = sort(100 - pc);
% Value thresholds at those quantiles
qVals = prctile(v, qpr);   % ascending thresholds
% Build class masks: other, then bands up to top
classMasks = cell(numel(qVals)+1,1);
classMasks{1} = v < qVals(1);                    % other (< qVal1)
for j = 1:numel(qVals)-1
    classMasks{j+1} = v >= qVals(j) & v < qVals(j+1);
end
classMasks{end} = v >= qVals(end);                % top (>= last)
nClasses = numel(classMasks);

% Colors: very light gray for "other", then gradient from pale orange to dark red
cols = cellClassColors(nClasses);

% Draw cells from low to high class to keep hotspots on top
msz = opt.CellMarkerSize; edgeC = opt.CellEdgeColor; lw = opt.CellEdgeWidth;
for j = 1:nClasses
    idx = classMasks{j};
    if any(idx)
        if (ischar(edgeC) || (isstring(edgeC) && isscalar(edgeC))) && strcmpi(char(edgeC), 'none')
            geoscatter(gx, lat(idx), lon(idx), msz, cols(j,:), 's', 'filled', 'MarkerEdgeColor', 'none');
        else
            geoscatter(gx, lat(idx), lon(idx), msz, cols(j,:), 's', 'filled', ...
                'MarkerEdgeColor', edgeC, 'LineWidth', max(lw, 0.01));
        end
    end
end

% View
geolimits(gx, [min(lat)-0.2 max(lat)+0.2], [min(lon)-0.2 max(lon)+0.2]);

% ---------------- ADMIN boundaries (above cells, below circles) ----------------
for i=1:R
    geoplot(gx, city_shps(i).Y, city_shps(i).X, 'Color', opt.AdminEdgeColor, 'LineWidth', opt.AdminLineWidth);
end

% ---------------- REGION / CITY OVERLAY CIRCLES ----------------
if useOverlay
    ovLon = opt.OverlayLon(:);
    ovLat = opt.OverlayLat(:);
    ovVal = opt.OverlayValues(:);
    ovNames = string(opt.OverlayNames(:));
    topMask = false(size(ovVal));
    if ~isempty(opt.OverlayTopMask)
        topMask = logical(opt.OverlayTopMask(:));
    end
    if numel(ovLon) ~= numel(ovVal) || numel(ovLat) ~= numel(ovVal) || numel(ovNames) ~= numel(ovVal) || numel(topMask) ~= numel(ovVal)
        error('Overlay lon/lat/names/values/top-mask must have matching lengths.');
    end
    if ~isempty(opt.OverlayValueEdges)
        edges = sort(opt.OverlayValueEdges(:)');
    else
        edges = suggest_overlay_edges(ovVal);
    end
    if edges(1) > 0
        edges = [0 edges];
    end
    if ~isinf(edges(end))
        edges = [edges inf];
    end
    edges = unique(edges,'stable');
    if numel(edges) < 2
        edges = [0 inf];
    end
    K = numel(edges)-1;
    Amin = opt.RegionSizeRange(1); Amax = opt.RegionSizeRange(2);
    size_per_class = linspace(Amin, Amax, K) * opt.RegionScale;
    circFace = opt.OverlayFaceColor;
    circEdge = opt.OverlayEdgeColor;
    edgeAlpha = opt.OverlayEdgeAlpha;
    topEdge = opt.OverlayTopEdgeColor;
    topEdgeAlpha = opt.OverlayTopEdgeAlpha;
    topLW = opt.OverlayTopLineWidth;
else
    if ~isempty(opt.RegionValueEdges)
        edges = sort(opt.RegionValueEdges(:)');
        if edges(1) > -Inf, edges = [min(min(medR),edges(1)) edges]; end
        if edges(end) <  Inf, edges = [edges max(max(medR),edges(end))]; end
    else
        Kdef = 5;
        edges = prctile(medR, linspace(0,100,Kdef+1));
        edges(1) = min(edges(1), min(medR)); edges(end) = max(edges(end), max(medR));
    end
    edges = unique(edges,'stable');
    if numel(edges) < 2, edges = [min(medR) max(medR)]; end
    K = numel(edges)-1;
    Amin = opt.RegionSizeRange(1); Amax = opt.RegionSizeRange(2);
    size_per_class = linspace(Amin, Amax, K) * opt.RegionScale;
    circFace = [0.98 0.80 0.25];
    circEdge = opt.RegionMarkerEdgeColor;
end

% Draw circles per class (increasing size with class index)
for k = 1:K
    if useOverlay
        if k < K
            inK = ovVal >= edges(k) & ovVal < edges(k+1);
        else
            inK = ovVal >= edges(k);
        end
        idxBase = inK & ~topMask;
        idxTop = inK & topMask;
        if any(idxBase)
            if opt.OverlayFilled
                hBase = geoscatter(gx, ovLat(idxBase), ovLon(idxBase), size_per_class(k), ...
                    'o','MarkerFaceColor',circFace,'MarkerEdgeColor',circEdge,'LineWidth',opt.RegionMarkerLineWidth);
                try
                    hBase.MarkerFaceAlpha = opt.OverlayFaceAlpha;
                catch
                end
            else
                hBase = geoscatter(gx, ovLat(idxBase), ovLon(idxBase), size_per_class(k), ...
                    'o','MarkerFaceColor','none','MarkerEdgeColor',circEdge,'LineWidth',opt.RegionMarkerLineWidth);
            end
            try
                hBase.MarkerEdgeAlpha = edgeAlpha;
            catch
            end
        end
        if any(idxTop)
            if opt.OverlayFilled
                hTop = geoscatter(gx, ovLat(idxTop), ovLon(idxTop), size_per_class(k), ...
                    'o','MarkerFaceColor',circFace,'MarkerEdgeColor',topEdge,'LineWidth',topLW);
                try
                    hTop.MarkerFaceAlpha = opt.OverlayTopFaceAlpha;
                catch
                end
            else
                hTop = geoscatter(gx, ovLat(idxTop), ovLon(idxTop), size_per_class(k), ...
                    'o','MarkerFaceColor','none','MarkerEdgeColor',topEdge,'LineWidth',topLW);
            end
            try
                hTop.MarkerEdgeAlpha = topEdgeAlpha;
            catch
            end
        end
    else
        if k < K
            inK = (medR >= edges(k)) & (medR < edges(k+1));
        else
            inK = (medR >= edges(k)) & (medR <= edges(k+1));
        end
        if any(inK)
            geoscatter(gx, cent(inK,2), cent(inK,1), size_per_class(k), ...
                'o','MarkerFaceColor',circFace,'MarkerEdgeColor',circEdge,'LineWidth',opt.RegionMarkerLineWidth);
        end
    end
end

% Labels (optional)
if useOverlay
    if opt.OverlayShowLabels
        for i = 1:numel(ovVal)
            lbl = sprintf('%s - %s', string(ovNames(i)), numfmt(ovVal(i)));
            text(gx, ovLat(i), ovLon(i), lbl, ...
                'FontSize',8,'Color',[0 0 0],'BackgroundColor',[1 1 1 0.85], ...
                'Margin',3,'HorizontalAlignment','center','VerticalAlignment','bottom');
        end
    end
elseif opt.ShowLabels
    for i = 1:R
        lbl = sprintf('%s - %s', string(city_names{i}), numfmt(medR(i)));
        text(gx, cent(i,2), cent(i,1), lbl, ...
            'FontSize',8,'Color',[0 0 0],'BackgroundColor',[1 1 1 0.85], ...
            'Margin',3,'HorizontalAlignment','center','VerticalAlignment','bottom');
    end
end

if useOverlay && opt.OverlayTopLabelCount > 0
    label_idx = find_top_unique_overlay_labels(ovVal, ovNames, opt.OverlayTopLabelCount);
    draw_overlay_leader_labels(gx, ovLon, ovLat, ovNames, label_idx);
    draw_overlay_highlight_rings(gx, ovLon, ovLat, ovVal, label_idx, edges, size_per_class, ...
        topEdge, max(topLW + 0.55, 1.8), topEdgeAlpha);
end

% ---------------- Combined legend (cells + regions) ----------------
unitStr = opt.Units; if ~isempty(unitStr), unitStr = [' ' unitStr]; end

% Cells legend proxies & labels (from top to low)
% Build human-readable bands using complements of qpr
topBands = 100 - qpr;           % e.g., [20 10 5 1] for qpr=[80 90 95 99]
nCuts = numel(qVals);
h_cell = gobjects(nClasses,1); t_cell = strings(nClasses,1);

% Top band
h_cell(1) = plot(nan,nan,'s','MarkerSize',9,'MarkerFaceColor',cols(end,:),'MarkerEdgeColor','k');
t_cell(1) = sprintf('Top %g%% cells \\geq %s%s', topBands(end), numfmt_sig2_tex(qVals(end)), unitStr);
% Middle bands (descending importance)
for j = nCuts-1:-1:1
    ci = nCuts - j + 1;                   % legend row index
    h_cell(ci) = plot(nan,nan,'s','MarkerSize',9,'MarkerFaceColor',cols(j+1,:),'MarkerEdgeColor','k');
    loV = qVals(j); hiV = qVals(j+1);
    loP = topBands(j+1); hiP = topBands(j);
    t_cell(ci) = sprintf('%g–%g%% cells [%s – %s)%s', loP, hiP, numfmt_sig2_tex(loV), numfmt_sig2_tex(hiV), unitStr);
end
% Other
h_cell(end) = plot(nan,nan,'s','MarkerSize',9,'MarkerFaceColor',cols(1,:),'MarkerEdgeColor','k');
t_cell(end) = sprintf('Other cells < %s%s', numfmt_sig2_tex(qVals(1)), unitStr);

% Region legend proxies (increasing size)
h_reg = gobjects(K,1); t_reg = strings(K,1);
for k = 1:K
    if useOverlay && ~opt.OverlayFilled
        h_reg(k) = plot(nan,nan,'o','MarkerSize',sqrt(size_per_class(k)), ...
            'MarkerFaceColor','none','MarkerEdgeColor',circEdge,'LineWidth',opt.RegionMarkerLineWidth);
    else
        h_reg(k) = plot(nan,nan,'o','MarkerSize',sqrt(size_per_class(k)), ...
            'MarkerFaceColor',circFace,'MarkerEdgeColor',circEdge,'LineWidth',opt.RegionMarkerLineWidth);
    end
    if k < K
        t_reg(k) = sprintf('[%s – %s)%s', numfmt_sig2_tex(edges(k)), numfmt_sig2_tex(edges(k+1)), unitStr);
    else
        t_reg(k) = sprintf('\\geq %s%s', numfmt_sig2_tex(edges(k)), unitStr);
    end
end

% Assemble legend: cells (top to low) and then regions
if useOverlay
    t_reg = build_overlay_rank_labels(edges, unitStr);
end
if useOverlay && opt.OverlayLegendDescending
    reg_ord = K:-1:1;
else
    reg_ord = 1:K;
end
leg = legend(gx, [h_cell; h_reg(reg_ord)], [t_cell; t_reg(reg_ord)], 'Location','southoutside','Orientation','vertical');
set(leg, 'Interpreter', 'tex');
% leg.ItemTokenSize = [12 12];

msz_max = 0;
for k = 1:numel(h_reg)
    if isgraphics(h_reg(k))
        msz_max = max(msz_max, get(h_reg(k),'MarkerSize'));   % MarkerSize is in points
    end
end
msz_max = max(msz_max, 9);  % at least as big as the cell squares

pad = opt.LegendTokenPad;   % e.g., 1.6 -> some headroom
try
    % ItemTokenSize = [token width, token height] in points
    leg.ItemTokenSize = [max(leg.ItemTokenSize(1), ceil(msz_max*pad)) ...
                         max(leg.ItemTokenSize(2), ceil(msz_max*pad))];
catch
    % Older MATLAB (no ItemTokenSize): shrink proxy markers to fit
    shrink = 0.75;  % gentle fallback
    for k = 1:numel(h_reg)
        if isgraphics(h_reg(k))
            set(h_reg(k),'MarkerSize',get(h_reg(k),'MarkerSize')*shrink);
        end
    end
end

title(gx, string(opt.FigTitle));

% Save
if ~isempty(opt.SaveAs)
    fn = char(opt.SaveAs);
    exportgraphics(f, fn, 'Resolution', 300);
    try
        [p,n,~]=fileparts(fn);
        exportgraphics(f, fullfile(p,[n '.pdf']), 'ContentType','vector');
    end
end

% Outputs
out = struct();
out.cell_percentile_cuts  = pc;
out.cell_value_thresholds = qVals;
out.region_edges          = edges;
out.region_median         = medR;
out.centroids             = cent;
out.figure_handle         = f;
end

% ===== Helpers =====
function cols = cellClassColors(n)
% First class = "other" in very light gray; remaining classes form a pale-to-dark gradient
if n<=1, cols = [0.95 0.95 0.95]; return; end
c_other = [0.95 0.95 0.95];
c_lo    = [0.99 0.85 0.60];   % pale orange
c_hi    = [0.75 0.00 0.00];   % dark red
cols = zeros(n,3);
cols(1,:) = c_other;
for k = 2:n
    t = (k-2)/max(1,(n-2));   % 0..1 across non-"other" bands
    cols(k,:) = (1-t)*c_lo + t*c_hi;
end
end

function s = numfmt(x)
% NUMFMT  Magnitude-aware number formatter.
    if isnan(x) || isinf(x)
        s = sprintf('%g', x);
        return;
    end
    if x == 0
        s = '0';
        return;
    end

    ax = abs(x);

    try
        if ax >= 1000
            fmt = java.text.DecimalFormat('###,##0');
            s = char(fmt.format(java.lang.Double(x)));
            return;
        end
    catch
        % Fall back to sprintf formatting below if Java formatting is unavailable.
    end

    if ax >= 100
        s = sprintf('%.0f', x);
    elseif ax >= 10
        s = sprintf('%.1f', x);
    elseif ax >= 1
        s = sprintf('%.2f', x);
    elseif ax >= 0.01
        s = sprintf('%.3f', x);
    elseif ax >= 0.001
        s = sprintf('%.4f', x);
    else
        s = sprintf('%.2e', x);
    end
end

function s = numfmt_sig2_tex(x)
% Two significant digits:
% - Use plain format when 1e-3 < |x| < 1e3
% - Use TeX scientific notation otherwise
if isnan(x) || isinf(x)
    s = sprintf('%g', x);
    return
end
if x == 0
    s = '0';
    return
end
if abs(x) > 1e-3 && abs(x) < 1e3
    s = numfmt_sig2_plain(x);
    return
end
[mant_num, mant_str, expo] = log10_scientific(x);
if abs(mant_num - 1) < 1e-12
    s = sprintf('10^{%d}', expo);
elseif abs(mant_num + 1) < 1e-12
    s = sprintf('-10^{%d}', expo);
else
    s = sprintf('%s\\times10^{%d}', mant_str, expo);
end
end

function [mant_num, mant_str, expo] = log10_scientific(x)
expo = floor(log10(abs(x)));
mant = x / 10^expo;
mant = round(mant, 1, 'significant');
if abs(mant) >= 10
    mant = mant / 10;
    expo = expo + 1;
end
mant_num = mant;
mant_str = sprintf('%.1f', mant);
if endsWith(mant_str, '.0')
    mant_str = mant_str(1:end-2);
end
end

function s = numfmt_sig2_plain(x)
v = round(x, 2, 'significant');
ax = abs(v);
if ax == 0
    s = '0';
    return
end
expo = floor(log10(ax));
decimals = max(0, 1 - expo);   % keep 2 significant digits
pattern = ['###,##0' repmat('0', 1, 0)];
if decimals > 0
    pattern = ['###,##0.' repmat('0', 1, decimals)];
end
try
    fmt = java.text.DecimalFormat(pattern);
    s = char(fmt.format(java.lang.Double(v)));
catch
    s = sprintf(['%0.' num2str(decimals) 'f'], v);
end
end

function t_reg = build_overlay_rank_labels(edges, unitStr)
K = numel(edges) - 1;
t_reg = strings(K, 1);
if K == 5
    t_reg(1) = sprintf('Other cities < %s%s', numfmt_sig2_tex(edges(2)), unitStr);
    t_reg(2) = sprintf('10–25%% cities [%s – %s)%s', numfmt_sig2_tex(edges(2)), numfmt_sig2_tex(edges(3)), unitStr);
    t_reg(3) = sprintf('5–10%% cities [%s – %s)%s', numfmt_sig2_tex(edges(3)), numfmt_sig2_tex(edges(4)), unitStr);
    t_reg(4) = sprintf('1–5%% cities [%s – %s)%s', numfmt_sig2_tex(edges(4)), numfmt_sig2_tex(edges(5)), unitStr);
    t_reg(5) = sprintf('Top 1%% cities \\geq %s%s', numfmt_sig2_tex(edges(5)), unitStr);
else
    for k = 1:K
        if k < K
            t_reg(k) = sprintf('Class %d cities [%s – %s)%s', k, numfmt_sig2_tex(edges(k)), numfmt_sig2_tex(edges(k+1)), unitStr);
        else
            t_reg(k) = sprintf('Top cities \\geq %s%s', numfmt_sig2_tex(edges(k)), unitStr);
        end
    end
end
end

function city_risk = load_ghs_wup_city_risk_overlay(ghs_shp_path, ghs_lookup_path, grid_risk_path)
if ~isfile(ghs_shp_path)
    error('Missing GHS-WUP shapefile: %s', ghs_shp_path);
end
if ~isfile(ghs_lookup_path)
    error('Missing GHS-WUP lookup file: %s', ghs_lookup_path);
end
if ~isfile(grid_risk_path)
    error('Missing grid risk file: %s', grid_risk_path);
end

Slookup = load(ghs_lookup_path, 'lookup');
lookup = Slookup.lookup;
Sgrid = load(grid_risk_path, ...
    'cell_informs_uni', ...
    'all_cell_fatality_base', 'all_cell_fatality_post', ...
    'all_cell_loss_base', 'all_cell_loss_post');
U = shaperead(ghs_shp_path);

n_uc = numel(lookup.uc_names);
if numel(U) ~= n_uc
    error('GHS-WUP shapefile/lookup urban-centre count mismatch: %d vs %d', numel(U), n_uc);
end

[U, centLon, centLat] = align_ghs_shapes_to_lookup(U, lookup);
lon = double(Sgrid.cell_informs_uni(:,2));
lat = double(Sgrid.cell_informs_uni(:,3));
uc = assign_points_to_urban_centres(lon, lat, U);
mask = uc > 0;
uid = uc(mask);

aaf_def = accumarray(uid, double(Sgrid.all_cell_fatality_base(mask)), [n_uc 1], @sum, 0);
aaf_cal = accumarray(uid, double(Sgrid.all_cell_fatality_post(mask)), [n_uc 1], @sum, 0);
aal_def = accumarray(uid, double(Sgrid.all_cell_loss_base(mask)), [n_uc 1], @sum, 0);
aal_cal = accumarray(uid, double(Sgrid.all_cell_loss_post(mask)), [n_uc 1], @sum, 0);

city_risk = struct();
city_risk.names = string({U.CITY_NAME})';
city_risk.wup_index = double([U.WUP_INDEX])';
city_risk.city_code = double([U.CITY_CODE])';
city_risk.pop_2025 = double([U.Y2025])';
city_risk.lon = centLon(:);
city_risk.lat = centLat(:);
city_risk.aaf_def = aaf_def;
city_risk.aaf_cal = aaf_cal;
city_risk.aal_def = aal_def;
city_risk.aal_cal = aal_cal;
city_risk.aaf_top_def = top_decile_mask(city_risk.aaf_def);
city_risk.aaf_top_cali = top_decile_mask(city_risk.aaf_cal);
city_risk.aal_top_def = top_decile_mask(city_risk.aal_def);
city_risk.aal_top_cali = top_decile_mask(city_risk.aal_cal);
city_risk.aaf_edges = suggest_overlay_edges(city_risk.aaf_cal);
city_risk.aal_edges = suggest_overlay_edges(city_risk.aal_cal);
city_risk.aaf_rank_edges = percentile_overlay_edges(city_risk.aaf_cal, [75 90 95 99]);
city_risk.aal_rank_edges = percentile_overlay_edges(city_risk.aal_cal, [75 90 95 99]);
city_risk.aal_definition = "total_direct_loss_grid_aggregation";
end

function [U_out, centLon, centLat] = align_ghs_shapes_to_lookup(U, lookup)
shp_key = double([U.WUP_INDEX])';
lookup_key = double(lookup.uc_wup_index(:));
[tf, loc] = ismember(lookup_key, shp_key);
if all(tf)
    U_out = U(loc);
else
    U_out = U;
end
n = numel(U_out);
centLon = nan(n,1);
centLat = nan(n,1);
for i = 1:n
    xi = double(U_out(i).X(:));
    yi = double(U_out(i).Y(:));
    good = ~isnan(xi) & ~isnan(yi);
    if any(good)
        centLon(i) = mean(xi(good));
        centLat(i) = mean(yi(good));
    else
        centLon(i) = double(U_out(i).PWC_LON);
        centLat(i) = double(U_out(i).PWC_LAT);
    end
end
end

function mask = top_decile_mask(values)
values = double(values(:));
valid = isfinite(values) & values > 0;
mask = false(size(values));
if ~any(valid)
    return
end
n_keep = max(1, ceil(0.10 * nnz(valid)));
[~, ord] = sort(values(valid), 'descend');
idx_valid = find(valid);
mask(idx_valid(ord(1:n_keep))) = true;
end

function edges = suggest_overlay_edges(values)
values = double(values(:));
values = values(isfinite(values) & values > 0);
if isempty(values)
    edges = [0 inf];
    return
end
q = prctile(values, [25 50 75 90 100]);
edges = unique([0 q inf], 'stable');
if numel(edges) < 2
    edges = [0 max(values) inf];
end
end

function plot_city_risk_change_scatter(values_def, values_cali, names, top_def, top_cali, metric_name, units_str, fig_title)
values_def = double(values_def(:));
values_cali = double(values_cali(:));
names = string(names(:)); %#ok<NASGU>
top_def = logical(top_def(:));
top_cali = logical(top_cali(:));
valid = isfinite(values_def) & isfinite(values_cali) & values_def > 0 & values_cali > 0;

figure('Color','w','Position',[140 120 740 620], 'Name', char(fig_title)); hold on
scatter(values_def(valid), values_cali(valid), 34, [0.46 0.46 0.46], ...
    'filled', 'MarkerFaceAlpha',0.82, 'MarkerEdgeColor','none');

lo = min([values_def(valid); values_cali(valid)]);
hi = max([values_def(valid); values_cali(valid)]);
plot([lo hi], [lo hi], '--', 'Color', [0.20 0.20 0.20], 'LineWidth', 1.2);

set(gca, 'XScale','log', 'YScale','log', 'FontSize',10);
xlabel(sprintf('Unconstrained city-level %s (%s)', metric_name, units_str));
ylabel(sprintf('Constrained city-level %s (%s)', metric_name, units_str));
title(fig_title, 'FontSize', 13, 'FontWeight', 'bold');
grid off
box on
set(gca, 'XMinorGrid', 'off', 'YMinorGrid', 'off');

rho_s = corr(values_def(valid), values_cali(valid), 'Type', 'Spearman', 'Rows', 'complete');
text(0.04, 0.96, sprintf('Spearman \\rho = %.2f', rho_s), ...
    'Units', 'normalized', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top', ...
    'FontSize', 10, ...
    'FontWeight', 'bold', ...
    'Color', [0.18 0.18 0.18], ...
    'BackgroundColor', [1 1 1 0.82], ...
    'Margin', 2);
end

function idx_keep = find_top_unique_overlay_labels(values, names, n_keep)
values = double(values(:));
names = string(names(:));
[~, ord] = sort(values, 'descend', 'MissingPlacement', 'last');
idx_keep = zeros(0,1);
seen = strings(0,1);
for i = 1:numel(ord)
    idx = ord(i);
    if ~isfinite(values(idx)) || values(idx) <= 0
        continue
    end
    this_name = strtrim(names(idx));
    if any(strcmpi(this_name, seen))
        continue
    end
    idx_keep(end+1,1) = idx; %#ok<AGROW>
    seen(end+1,1) = this_name; %#ok<AGROW>
    if numel(idx_keep) >= n_keep
        break
    end
end
end

function edges = percentile_overlay_edges(values, pct_breaks)
values = double(values(:));
values = values(isfinite(values) & values > 0);
if isempty(values)
    edges = [0 inf];
    return
end
pct_breaks = sort(unique(double(pct_breaks(:)')));
q = prctile(values, pct_breaks);
edges = unique([0 q inf], 'stable');
if numel(edges) < 2
    edges = [0 max(values) inf];
end
end

function draw_overlay_leader_labels(gx, ovLon, ovLat, ovNames, idx_keep)
if isempty(idx_keep)
    return
end

[lat_lim, lon_lim] = geolimits(gx);
lat_span = max(diff(lat_lim), 1);
lon_span = max(diff(lon_lim), 1);

offsets = [
     0.070  0.018
     0.060 -0.030
    -0.075  0.020
    -0.070 -0.020
     0.055  0.045
];

for i = 1:numel(idx_keep)
    idx = idx_keep(i);
    lon0 = double(ovLon(idx));
    lat0 = double(ovLat(idx));
    dlon = offsets(mod(i-1,size(offsets,1))+1,1) * lon_span;
    dlat = offsets(mod(i-1,size(offsets,1))+1,2) * lat_span;
    lon1 = min(max(lon0 + dlon, lon_lim(1) + 0.03*lon_span), lon_lim(2) - 0.03*lon_span);
    lat1 = min(max(lat0 + dlat, lat_lim(1) + 0.03*lat_span), lat_lim(2) - 0.03*lat_span);

    geoplot(gx, [lat0 lat1], [lon0 lon1], '-', 'Color', [0.10 0.10 0.10], 'LineWidth', 0.75);

    if lon1 >= lon0
        h_align = 'left';
    else
        h_align = 'right';
    end

    text(gx, lat1, lon1, char(ovNames(idx)), ...
        'FontSize', 9, ...
        'FontWeight', 'bold', ...
        'Color', [0.10 0.10 0.10], ...
        'BackgroundColor', [1 1 1 0.88], ...
        'Margin', 2, ...
        'HorizontalAlignment', h_align, ...
        'VerticalAlignment', 'middle', ...
        'Clipping', 'on');
end
end

function uc = assign_points_to_urban_centres(x, y, U)
n = numel(U);
uc = zeros(numel(x), 1);
for i = 1:n
    xi = double(U(i).X(:));
    yi = double(U(i).Y(:));
    good = ~isnan(xi) & ~isnan(yi);
    if nnz(good) < 3
        continue
    end
    xv = xi(good); yv = yi(good);
    cand = (x >= min(xv)) & (x <= max(xv)) & (y >= min(yv)) & (y <= max(yv)) & (uc == 0);
    if ~any(cand)
        continue
    end
    idx_cand = find(cand);
    xc = x(idx_cand);
    yc = y(idx_cand);
    inside = false(numel(idx_cand), 1);
    sep = isnan(xi) | isnan(yi);
    brk = [0; find(sep); numel(xi)+1];
    for k = 1:numel(brk)-1
        s = brk(k) + 1;
        e = brk(k+1) - 1;
        if e - s + 1 < 3
            continue
        end
        inside = inside | inpolygon(xc, yc, xi(s:e), yi(s:e));
    end
    uc(idx_cand(inside)) = i;
end
uc = uint16(uc);
end

function draw_overlay_highlight_rings(gx, ovLon, ovLat, ovVal, idx_keep, edges, size_per_class, edgeColor, lineW, edgeAlpha)
if isempty(idx_keep)
    return
end
for i = 1:numel(idx_keep)
    idx = idx_keep(i);
    v = ovVal(idx);
    k = find(v >= edges(1:end-1) & v < edges(2:end), 1, 'last');
    if isempty(k)
        if v >= edges(end-1)
            k = numel(size_per_class);
        else
            k = 1;
        end
    end
    h = geoscatter(gx, ovLat(idx), ovLon(idx), size_per_class(k), ...
        'o', 'MarkerFaceColor', 'none', 'MarkerEdgeColor', edgeColor, 'LineWidth', lineW);
    try
        h.MarkerEdgeAlpha = min(max(edgeAlpha + 0.04, 0), 1);
    catch
    end
end
end

function [share_base,share_post]=plot_region_share_dumbbell(city_names, share_base, share_post, sort_idx,...
    yLabelStr, titleStr)
%PLOT_REGION_SHARE_DUMBBELL Vertical dumbbell for regional hotspot shares.
%
%   plot_region_share_dumbbell(city_names, share_base, share_post)
%   compares the regional shares of hotspots between a default and a
%   calibrated model. Inputs share_base and share_post can be counts or
%   percentages; they will be normalised to sum to 100%.
%
%   plot_region_share_dumbbell(..., yLabelStr, titleStr) lets you specify
%   the y-axis label and figure title.
%
%   city_names : 1xR or Rx1 cell array of region names
%   share_base : Rx1 numeric vector (default model)
%   share_post : Rx1 numeric vector (calibrated model)

    % --- input handling ---------------------------------------------------
    if nargin < 4 || isempty(yLabelStr)
        yLabelStr = 'Share of top-1% loss hotspots (%)';
    end
    if nargin < 5 || isempty(titleStr)
        titleStr  = 'Regional share of top-1% hotspots: default vs calibrated';
    end

    % ensure column vectors
    share_base = share_base(:);
    share_post = share_post(:);

    nRegion = numel(share_base);
    if numel(share_post) ~= nRegion
        error('share_base and share_post must have the same length.');
    end
    if numel(city_names) ~= nRegion
        error('city_names length must match share vectors.');
    end

    % normalise to percentages (each model sums to 100)
    share_base = 100 * share_base ./ sum(share_base);
    share_post = 100 * share_post ./ sum(share_post);

    % sort regions by calibrated share (descending)
    % [share_post_sorted, sort_idx] = sort(share_post, 'descend');
    % share_base_sorted = share_base(sort_idx);
    share_base_sorted = share_base(sort_idx);
    share_post_sorted = share_post(sort_idx);

    city_names_sorted = city_names(sort_idx);

    % --- plotting ---------------------------------------------------------
    x = 1:nRegion;

    % figure; hold on;

    for r = 1:nRegion
        base_r = share_base_sorted(r);
        post_r = share_post_sorted(r);

        % colour: red if calibrated share increased, blue if decreased
        if post_r > base_r
            col = [0.85 0.33 0.10];   % red
        elseif post_r < base_r
            col = [0.00 0.45 0.74];   % blue
        else
            col = [0.5 0.5 0.5];      % grey (no change)
        end

        % % vertical line: default -> calibrated
        % plot([x(r) x(r)], [base_r post_r], '-', ...
        %     'Color', col, 'LineWidth', 1);
        % 
        % % small hollow circle: default
        % plot(x(r), base_r, 'o', ...
        %     'MarkerSize', 4, ...
        %     'MarkerEdgeColor', col, ...
        %     'MarkerFaceColor', 'w');
        % 
        % % large filled circle: calibrated
        % plot(x(r), post_r, 'o', ...
        %     'MarkerSize', 7, ...
        %     'MarkerEdgeColor', col, ...
        %     'MarkerFaceColor', col);

        % vertical line: default -> calibrated
        plot([base_r post_r], [x(r) x(r)], '-', ...
            'Color', col, 'LineWidth', 1);

        % small hollow circle: default
        plot(base_r, x(r), 'o', ...
            'MarkerSize', 4, ...
            'MarkerEdgeColor', col, ...
            'MarkerFaceColor', 'w');

        % large filled circle: calibrated
        plot(post_r, x(r), 'o', ...
            'MarkerSize', 7, ...
            'MarkerEdgeColor', col, ...
            'MarkerFaceColor', col);

    end

    % xlim([0.5 nRegion+0.5]);
    % ylim([0, max([share_base_sorted; share_post_sorted]) * 1.1]);
    % 
    % set(gca, 'XTick', x, 'XTickLabel', city_names_sorted, ...
    %          'XTickLabelRotation', 45, ...
    %          'TickDir', 'out');

    ylim([0.5 nRegion+0.5]);
    xlim([0, max([share_base_sorted; share_post_sorted]) * 1.1]);

    set(gca, 'YTick', x, 'YTickLabel', city_names_sorted, ...
             'TickDir', 'out');

    % ylabel(yLabelStr);
    grid off;
    box off;

    % legend: small = default, large = calibrated
    % h_def = plot(nan, nan, 'o', 'MarkerSize', 4, ...
    %     'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'w');
    % h_cal = plot(nan, nan, 'o', 'MarkerSize', 7, ...
    %     'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'k');
    % legend([h_def, h_cal], {'Default model', 'Calibrated model'}, ...
    %        'Location', 'northoutside', 'Orientation', 'horizontal');
    % 
    % title(titleStr);
end
