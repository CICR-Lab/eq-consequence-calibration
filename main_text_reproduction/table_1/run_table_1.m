function out = run_table_1()
%RUN_TABLE_1 Format Table 1 from the packaged source data.

script_dir = fileparts(mfilename("fullpath"));
source_file = fullfile(script_dir, "source_data", "table_1_source_data.csv");
out_dir = fullfile(script_dir, "outputs");
if ~exist(out_dir, "dir")
    mkdir(out_dir);
end

T = readtable(source_file, "TextType", "string");

formatted = table();
formatted.Section = T.Section;
formatted.("Consequence metric") = T.Metric;
formatted.("Unconstrained (95% PI)") = compose_interval_column( ...
    T.UnconstrainedMedian, T.UnconstrainedLow, T.UnconstrainedHigh);
formatted.("Constrained (95% PI)") = compose_interval_column( ...
    T.ConstrainedMedian, T.ConstrainedLow, T.ConstrainedHigh);
formatted.Benchmarks = T.Benchmark;

out.csv = fullfile(out_dir, "table_1_formatted.csv");
writetable(formatted, out.csv);

out.preview = fullfile(out_dir, "table_1_preview.txt");
write_preview_file(out.preview, formatted);

fprintf('\nTable 1 files written to:\n');
fprintf('  %s\n', out.csv);
fprintf('  %s\n', out.preview);
end

function out = compose_interval_column(mid, low, high)
n = numel(mid);
out = strings(n, 1);
for i = 1:n
    out(i) = format_interval(mid(i), low(i), high(i));
end
end

function txt = format_interval(mid, low, high)
txt = string(sprintf('%s (%s-%s)', ...
    format_integer(mid), format_integer(low), format_integer(high)));
end

function txt = format_integer(x)
x = round(double(x));
txt = string(insert_commas(sprintf('%.0f', x)));
end

function txt = insert_commas(txt)
negative = startsWith(txt, '-');
if negative
    txt = txt(2:end);
end

parts = strings(0, 1);
while strlength(txt) > 3
    parts = [string(extractAfter(txt, strlength(txt) - 3)); parts]; %#ok<AGROW>
    txt = extractBefore(txt, strlength(txt) - 2);
end
parts = [string(txt); parts];
txt = strjoin(cellstr(parts), ',');
if negative
    txt = "-" + txt;
end
txt = char(txt);
end

function write_preview_file(out_file, T)
lines = strings(0, 1);
lines(end+1) = "Table 1 | Unconstrained and constrained estimates of 2025 Mw 7.7 earthquake consequences and annual seismic risk"; %#ok<AGROW>
lines(end+1) = ""; %#ok<AGROW>

current_section = "";
for i = 1:height(T)
    if T.Section(i) ~= current_section
        current_section = T.Section(i);
        lines(end+1) = current_section; %#ok<AGROW>
    end
    lines(end+1) = sprintf('%s | %s | %s | %s', ...
        T.("Consequence metric")(i), ...
        T.("Unconstrained (95% PI)")(i), ...
        T.("Constrained (95% PI)")(i), ...
        T.Benchmarks(i)); %#ok<AGROW>
end

fid = fopen(out_file, 'w');
cleanup = onCleanup(@() fclose(fid));
for i = 1:numel(lines)
    fprintf(fid, '%s\n', lines(i));
end
end
