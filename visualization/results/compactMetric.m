function value_text = compactMetric(value)
    if ~isfinite(value)
        value_text = 'nan';
        return;
    end
    value_text = sprintf('%+.2g', value);
end
