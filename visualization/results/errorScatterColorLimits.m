function limits = errorScatterColorLimits(values)
    values = values(isfinite(values));
    if isempty(values)
        limits = [0, 1];
        return;
    end

    upper_limit = max(values, [], "all");
    if ~(isfinite(upper_limit) && upper_limit > 0)
        upper_limit = 1;
    end
    limits = [0, upper_limit];
end
