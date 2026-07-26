function vmax = finiteAbsMax(values, default_value)
    values = abs(values(isfinite(values)));
    if isempty(values)
        vmax = default_value;
    else
        vmax = max(values, [], "all");
    end
    if ~(isfinite(vmax) && vmax > 0)
        vmax = default_value;
    end
end
