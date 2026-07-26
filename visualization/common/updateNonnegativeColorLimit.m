function updateNonnegativeColorLimit(ax, values, default_upper)
    upper_limit = finiteMax(values, default_upper);
    upper_limit = max(upper_limit, default_upper);
    clim(ax, [0, upper_limit]);
end
