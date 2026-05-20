function export_figure_png(fig_handle, png_path)
%EXPORT_FIGURE_PNG Export a figure at 300 dpi, creating parent folders when needed.

png_path = char(string(png_path));
out_dir = fileparts(png_path);
if ~isempty(out_dir) && ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

exportgraphics(fig_handle, png_path, 'Resolution', 300);
end
