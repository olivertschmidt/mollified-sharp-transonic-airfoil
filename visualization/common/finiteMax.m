function vmax = finiteMax(values, default_value)
    values = values(isfinite(values));
    if isempty(values)
        vmax = default_value;
    else
        vmax = max(values, [], "all");
    end
    if ~(isfinite(vmax) && vmax > 0)
        vmax = default_value;
    end
end
