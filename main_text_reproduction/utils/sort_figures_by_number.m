function figs_sorted = sort_figures_by_number(figs)
%SORT_FIGURES_BY_NUMBER Sort figure handles by MATLAB figure number.

if isempty(figs)
    figs_sorted = figs;
    return
end

nums = arrayfun(@(h) h.Number, figs);
[~, ord] = sort(nums);
figs_sorted = figs(ord);
end
