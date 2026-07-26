function [p_tilde, p_star, eta, p_star_l_components, eta_l_components] = mollifyPressureCDF( ...
    p, s, g_sigma_operator, invalid_mask, xq, Yq, dx, dy, shock_region_masks, shock_side_masks, cdf_integration_domain, eta_support_tol, eta_normalization, shock_sector_defs, airfoil_interior_field_mode, eta_smoothing_denominator, eta_normalization_options)

    if nargin < 9
        shock_region_masks = true(size(invalid_mask));
    end
    shock_region_masks = logical(shock_region_masks);
    if ismatrix(shock_region_masks)
        shock_region_masks = reshape(shock_region_masks, [size(invalid_mask), 1]);
    end
    if nargin < 10 || isempty(shock_side_masks)
        shock_side_masks = true(size(shock_region_masks));
    end
    shock_side_masks = logical(shock_side_masks);
    if ismatrix(shock_side_masks)
        shock_side_masks = reshape(shock_side_masks, [size(invalid_mask), 1]);
    end
    if nargin < 11
        cdf_integration_domain = "local_support";
    end
    if nargin < 12
        eta_support_tol = 1e-12;
    end
    if nargin < 13
        eta_normalization = "global_peak";
    end
    if nargin < 14
        shock_sector_defs = [];
    end
    if nargin < 15
        airfoil_interior_field_mode = "nearest";
    end
    if nargin < 16
        eta_smoothing_denominator = [];
    end
    if nargin < 17
        eta_normalization_options = struct();
    end
    cdf_integration_domain = sanitizeCDFIntegrationDomain(cdf_integration_domain);
    eta_support_tol = sanitizeEtaSupportTolerance(eta_support_tol);
    eta_normalization = sanitizeEtaNormalization(eta_normalization);
    airfoil_interior_field_mode = sanitizeAirfoilInteriorFieldMode(airfoil_interior_field_mode);
    p_work = applyAirfoilInteriorFieldMode(p, invalid_mask, airfoil_interior_field_mode);
    eta = zeros(size(p));
    eta_l_components = zeros([size(p), size(shock_region_masks, 3)]);
    p_star_l_components = zeros([size(p), size(shock_region_masks, 3)]);
    if ~any(shock_region_masks(:))
        p_tilde = p_work;
        p_tilde(~isfinite(p)) = 0;
        p_tilde(invalid_mask) = 0;
        p_star = zeros(size(p_work));
        p_star(~isfinite(p_star)) = 0;
        p_star(invalid_mask) = 0;
        return;
    end

    % ndgrid convention: x varies along dim 1 (rows), y along dim 2 (cols).
    % gradient() returns the dim-2 derivative first, so the x-derivative
    % (dim 1) is the second output; spacings must be swapped accordingly.
    [~, dp_dx] = gradient(p_work, dy, dx);
    dp_dx(~isfinite(dp_dx)) = 0;

    bridge_context = makeEtaSurfaceBridgeContext(shock_sector_defs, Yq);
    eta_prime_components = buildEtaPrimeComponents( ...
        s, invalid_mask, g_sigma_operator, shock_region_masks, shock_side_masks, ...
        eta_normalization, bridge_context, eta_smoothing_denominator, dx, ...
        eta_normalization_options);

    [eta_l_components, eta] = partitionEtaPrimeComponents(eta_prime_components);
    if ~any(eta(:) > 0)
        p_tilde = p_work;
        p_tilde(~isfinite(p)) = 0;
        p_tilde(invalid_mask) = 0;
        p_star = zeros(size(p_work));
        p_star(~isfinite(p_star)) = 0;
        p_star(invalid_mask) = 0;
        return;
    end

    switch cdf_integration_domain
        case "local_support"
            [p_tilde, p_star_l_components] = reconstructLocalCDFPressure( ...
                p_work, dp_dx, eta_l_components, xq(:), eta_support_tol, invalid_mask);
        case "full_domain_left_anchor"
            [p_tilde, p_star_l_components] = reconstructFullDomainCDFPressure( ...
                p_work, dp_dx, eta_l_components, xq(:), eta_support_tol, invalid_mask);
    end
    p_tilde(~isfinite(p)) = 0;
    p_tilde = applyAirfoilInteriorFieldMode( ...
        p_tilde, invalid_mask, airfoil_interior_field_mode);

    p_star = p_work - p_tilde;
    p_star(~isfinite(p_star)) = 0;
    p_star_l_components = enforceComponentSumMatchesTotal( ...
        p_star_l_components, p_star, eta_l_components);
end
