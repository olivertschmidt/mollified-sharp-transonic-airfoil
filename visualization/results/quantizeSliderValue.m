function value = quantizeSliderValue(value, limits, n_steps)
    limits = double(limits(:)');
    value = double(value);
    n_steps = max(1, round(double(n_steps)));
    if numel(limits) < 2 || any(~isfinite(limits(1:2))) || limits(2) <= limits(1)
        return;
    end
    step = (limits(2) - limits(1)) / n_steps;
    value = limits(1) + step * round((value - limits(1)) / step);
    value = min(max(value, limits(1)), limits(2));
end
