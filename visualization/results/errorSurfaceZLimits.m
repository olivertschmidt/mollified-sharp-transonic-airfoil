function limits = errorSurfaceZLimits(error_values, shared_limits)
    limits = shared_limits;
    if numel(limits) ~= 2 || any(~isfinite(limits)) || limits(2) <= limits(1)
        limits = finiteRange(error_values, [0, 1], 0.02);
    end
end
