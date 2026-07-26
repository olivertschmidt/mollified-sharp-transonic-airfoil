function value_text = compactPercentError(value)
    if ~isfinite(value)
        value_text = 'n/a';
        return;
    end
    value_text = fixedSignificantText(value, 2);
end
