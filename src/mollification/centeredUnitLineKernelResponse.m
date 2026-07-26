function line_peak = centeredUnitLineKernelResponse(g_sigma_operator)
    line_peak = NaN;
    if isempty(g_sigma_operator) || ~isstruct(g_sigma_operator) || ...
            ~isfield(g_sigma_operator, "kernel")
        return;
    end

    kernel = double(g_sigma_operator.kernel);
    kernel(~isfinite(kernel) | kernel < 0) = 0;
    if ~any(kernel(:) > 0)
        return;
    end

    center = (size(kernel) + 1) / 2;
    [I, ~] = ndgrid((1:size(kernel, 1)) - center(1), ...
        (1:size(kernel, 2)) - center(2));
    line_mask = abs(I) <= 0.5;
    line_peak = sum(kernel(line_mask), "omitnan");
end
