function limits = finiteRange(values, default_limits, padding_fraction)
    if nargin < 3 || isempty(padding_fraction)
        padding_fraction = 0.04;
    end
    padding_fraction = max(0, double(padding_fraction));
    values = values(isfinite(values));
    if isempty(values)
        limits = default_limits;
        return;
    end

    limits = [min(values, [], "all"), max(values, [], "all")];
    if ~all(isfinite(limits))
        limits = default_limits;
        return;
    end
    if limits(2) <= limits(1)
        half_width = 1;
        if padding_fraction > 0
            half_width = max(padding_fraction * max(abs(limits(1)), 1), eps);
        end
        limits = limits(1) + [-half_width, half_width];
        return;
    end

    padding = padding_fraction * diff(limits);
    limits = limits + [-padding, padding];
end
