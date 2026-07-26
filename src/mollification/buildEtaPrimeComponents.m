function [eta_prime_components, s_components] = buildEtaPrimeComponents( ...
        s, invalid_mask, g_sigma_operator, shock_region_masks, shock_side_masks, eta_normalization, eta_surface_bridge_context, eta_smoothing_denominator, x_spacing, eta_normalization_options)
    if nargin < 4
        shock_region_masks = true(size(invalid_mask));
    end
    shock_region_masks = logical(shock_region_masks);
    if ismatrix(shock_region_masks)
        shock_region_masks = reshape(shock_region_masks, [size(invalid_mask), 1]);
    end
    if nargin < 5 || isempty(shock_side_masks)
        shock_side_masks = true(size(shock_region_masks));
    end
    if nargin < 6
        eta_normalization = "global_peak";
    end
    if nargin < 7
        eta_surface_bridge_context = [];
    end
    if nargin < 8
        eta_smoothing_denominator = [];
    end
    if nargin < 9 || isempty(x_spacing)
        x_spacing = 1;
    end
    if nargin < 10
        eta_normalization_options = struct();
    end
    eta_normalization = sanitizeEtaNormalization(eta_normalization);
    shock_side_masks = logical(shock_side_masks);
    if ismatrix(shock_side_masks)
        shock_side_masks = reshape(shock_side_masks, [size(invalid_mask), 1]);
    end

    smoothing_invalid_mask = false(size(invalid_mask));
    if isempty(eta_smoothing_denominator)
        denominator = maskedKernelDenominator(g_sigma_operator, smoothing_invalid_mask);
    else
        denominator = eta_smoothing_denominator;
    end
    s_components = buildBridgedShockSComponents( ...
        s, invalid_mask, shock_region_masks, shock_side_masks, eta_surface_bridge_context);

    eta_prime_components = zeros(size(s_components));
    n_shocks = size(s_components, 3);
    for shock_idx = 1:n_shocks
        shock_region_mask = shock_region_masks(:, :, min(shock_idx, size(shock_region_masks, 3)));
        shock_side_mask = shock_side_masks(:, :, min(shock_idx, size(shock_side_masks, 3)));
        if ~any(shock_region_mask(:))
            continue;
        end

        s_shock = s_components(:, :, shock_idx);
        if eta_normalization == "binary_global_peak" || eta_normalization == "binary_line_peak"
            s_shock = double(s_shock > 0);
        end
        s_sigma_shock = maskedKernelSmoothFixed( ...
            s_shock, g_sigma_operator, denominator, smoothing_invalid_mask);
        s_sigma_shock(~isfinite(s_sigma_shock) | s_sigma_shock < 0) = 0;
        s_sigma_shock(~shock_side_mask) = 0;
        if eta_normalization == "binary_line_peak"
            eta_shock = normalizeSmoothedIndicatorByLinePeak( ...
                s_sigma_shock, g_sigma_operator);
        elseif eta_normalization == "wall_peak"
            eta_shock = normalizeSmoothedIndicatorByWallProfile( ...
                s_sigma_shock, shock_region_mask, shock_side_mask, shock_idx, ...
                eta_surface_bridge_context);
        else
            eta_shock = normalizeSmoothedIndicator( ...
                s_sigma_shock, eta_normalization, x_spacing, eta_normalization_options);
        end
        if eta_normalization == "binary_global_peak"
            eta_shock = nearestNeighborEtaCenterlineBridge( ...
                eta_shock, shock_region_mask, shock_side_mask, shock_idx, ...
                eta_surface_bridge_context);
        end
        if any(eta_shock(:) > 0)
            eta_prime_components(:, :, shock_idx) = eta_shock;
        end
    end
end
