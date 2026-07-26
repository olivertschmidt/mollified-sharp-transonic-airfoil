function is_binary = isBinaryShockSource(s_source, active_mask)
    values = double(s_source(active_mask));
    values = values(isfinite(values) & values > 0);
    is_binary = ~isempty(values) && all(abs(values - 1) <= 1e-10);
end
