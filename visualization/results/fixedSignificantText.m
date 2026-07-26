function value_text = fixedSignificantText(value, n_digits)
    value_abs = abs(value);
    if value_abs == 0
        value_text = '+0';
        return;
    end

    n_decimals = max(n_digits - 1 - floor(log10(value_abs)), 0);
    value_text = sprintf('%+.*f', n_decimals, value);
end
