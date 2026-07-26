function limits = symmetricPressureColorLimits(values)
    values = values(isfinite(values));
    if isempty(values)
        limits = [-1, 1];
        return;
    end

    p_limit = abs(min(values, [], "all"));
    if ~(isfinite(p_limit) && p_limit > 0)
        p_limit = max(abs(values), [], "all");
    end
    if ~(isfinite(p_limit) && p_limit > 0)
        p_limit = 1;
    end
    limits = [-p_limit, p_limit];
end
