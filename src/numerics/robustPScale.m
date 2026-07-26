function p_scale = robustPScale(values, floor_fraction)
    values = values(isfinite(values));
    if isempty(values)
        p_scale = 1;
        return;
    end

    values = sort(values(:));
    n = numel(values);
    p01 = values(max(1, floor(0.01 * n)));
    p99 = values(max(1, ceil(0.99 * n)));
    p_scale = p99 - p01;

    fallback = max(abs(values));
    p_floor = floor_fraction * max(fallback, 1);
    if ~(isfinite(p_scale) && p_scale > p_floor)
        p_scale = p_floor;
    end
end
