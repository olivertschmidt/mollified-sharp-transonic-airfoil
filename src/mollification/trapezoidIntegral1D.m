function integral_value = trapezoidIntegral1D(x_values, y_values)
    x_values = x_values(:);
    y_values = y_values(:);
    if numel(x_values) ~= numel(y_values)
        error("trapezoidIntegral1D:SizeMismatch", ...
            "x_values and y_values must have the same number of elements.");
    end

    finite_mask = isfinite(x_values) & isfinite(y_values);
    x_values = x_values(finite_mask);
    y_values = y_values(finite_mask);
    if numel(x_values) < 2
        integral_value = 0;
        return;
    end

    integral_value = trapz(x_values, y_values);
end
