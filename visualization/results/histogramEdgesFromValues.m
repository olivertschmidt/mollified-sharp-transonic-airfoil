function edges = histogramEdgesFromValues(values, n_bins)
    values = values(isfinite(values));
    if nargin < 2
        n_bins = 16;
    end
    if isempty(values)
        edges = linspace(0, 1, n_bins + 1);
        return;
    end
    lower = min(values, [], "all");
    upper = max(values, [], "all");
    if ~(isfinite(lower) && isfinite(upper) && upper > lower)
        lower = min(0, lower);
        upper = max(1, upper + 1);
    end
    padding = 0.02 * max(upper - lower, eps(max(abs([lower, upper, 1]))));
    edges = linspace(lower - padding, upper + padding, n_bins + 1);
end
