function eta = normalizeSmoothedIndicator(s_sigma, eta_normalization, x_spacing, eta_normalization_options)
    % ndgrid convention: x is dim 1 and y is dim 2.  The Theory Guide's
    % row-wise normalization is therefore a column-wise operation here.
    if nargin < 2
        eta_normalization = "global_peak";
    end
    if nargin < 3 || isempty(x_spacing)
        x_spacing = 1;
    end
    if nargin < 4
        eta_normalization_options = struct();
    end
    eta_normalization = sanitizeEtaNormalization(eta_normalization);
    x_spacing = sanitizePositiveScalar(x_spacing, "eta normalization x_spacing");
    s_sigma = double(s_sigma);
    s_sigma(~isfinite(s_sigma) | s_sigma < 0) = 0;
    if eta_normalization == "none"
        eta = s_sigma;
        return;
    end

    eta = zeros(size(s_sigma));
    global_peak = max(s_sigma, [], "all", "omitnan");
    if ~(isfinite(global_peak) && global_peak > 0)
        return;
    end
    if eta_normalization == "global_peak" || eta_normalization == "binary_global_peak"
        eta = min(s_sigma / global_peak, 1);
        return;
    end

    row_peak = max(s_sigma, [], 1);
    if eta_normalization == "guarded_row_peak"
        min_peak_fraction = guardedRowPeakMinPeakFraction(eta_normalization_options);
        min_width = guardedRowPeakMinWidth(eta_normalization_options);
        transition_power = guardedRowPeakTransitionPower(eta_normalization_options);
        row_mass = sum(s_sigma, 1, "omitnan") * x_spacing;
        row_width = row_mass ./ max(row_peak, eps(global_peak));
        peak_weight = softRatioWeight( ...
            row_peak ./ max(min_peak_fraction * global_peak, eps(global_peak)), ...
            transition_power);
        if min_width > 0
            width_weight = softRatioWeight(row_width ./ min_width, transition_power);
        else
            width_weight = ones(size(row_width));
        end
        row_weight = sqrt(peak_weight .* width_weight);
        eta_global = min(s_sigma / global_peak, 1);
        eta_row = zeros(size(s_sigma));
        active_rows = row_peak > max(eps(global_peak), 1e-12 * global_peak);
        eta_row(:, active_rows) = s_sigma(:, active_rows) ./ row_peak(active_rows);
        eta = eta_global .* (1 - row_weight) + eta_row .* row_weight;
        eta(~isfinite(eta) | eta < 0) = 0;
        eta = min(eta, 1);
        return;
    end

    active_rows = row_peak > max(eps(global_peak), 1e-12 * global_peak);
    eta(:, active_rows) = s_sigma(:, active_rows) ./ row_peak(active_rows);
    eta(~isfinite(eta) | eta < 0) = 0;
    eta = min(eta, 1);
end
