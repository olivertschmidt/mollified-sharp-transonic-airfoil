function limit_value = percentileAbsLimit(values, pct, default_value)
    values = abs(values(isfinite(values)));
    if isempty(values)
        limit_value = default_value;
        return;
    end

    values = sort(values(:));
    pct = min(max(double(pct), 0), 100);
    idx = max(1, min(numel(values), ceil((pct / 100) * numel(values))));
    limit_value = values(idx);
    if ~(isfinite(limit_value) && limit_value > 0)
        limit_value = default_value;
    end
end
