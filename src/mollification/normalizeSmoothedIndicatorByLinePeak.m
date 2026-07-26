function eta = normalizeSmoothedIndicatorByLinePeak(s_sigma, g_sigma_operator)
    s_sigma = double(s_sigma);
    s_sigma(~isfinite(s_sigma) | s_sigma < 0) = 0;
    eta = zeros(size(s_sigma));

    line_peak = centeredUnitLineKernelResponse(g_sigma_operator);
    if ~(isfinite(line_peak) && line_peak > 0)
        return;
    end

    eta = s_sigma / line_peak;
    eta(~isfinite(eta) | eta < 0) = 0;
    eta = min(eta, 1);
end
