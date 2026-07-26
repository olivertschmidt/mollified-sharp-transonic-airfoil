function [p_tilde_train, p_star_train, eta_train, p_star_l_train, eta_l_train] = buildMollifiedPressureTrainingSnapshots( ...
    p_cart_train, s_train, inside_airfoil, g_sigma_operator, grid_size, xq, Yq, dx, dy, ...
    sector_defs, has_shock_sector, cdf_integration_domain, eta_support_tol, eta_normalization, ...
    airfoil_interior_field_mode, eta_normalization_options)

    if nargin < 12
        cdf_integration_domain = "local_support";
    end
    if nargin < 13
        eta_support_tol = 1e-12;
    end
    if nargin < 14
        eta_normalization = "global_peak";
    end
    if nargin < 15
        airfoil_interior_field_mode = "nearest";
    end
    if nargin < 16
        eta_normalization_options = struct();
    end
    cdf_integration_domain = sanitizeCDFIntegrationDomain(cdf_integration_domain);
    eta_support_tol = sanitizeEtaSupportTolerance(eta_support_tol);
    eta_normalization = sanitizeEtaNormalization(eta_normalization);
    airfoil_interior_field_mode = sanitizeAirfoilInteriorFieldMode(airfoil_interior_field_mode);

    n_train = size(p_cart_train, 1);
    n_grid_nodes = prod(grid_size);
    p_tilde_train = zeros(n_train, n_grid_nodes, "single");
    p_star_train = zeros(n_train, n_grid_nodes, "single");
    eta_train = zeros(n_train, n_grid_nodes, "single");
    p_star_l_train = zeros(n_train, n_grid_nodes, numel(sector_defs), "single");
    eta_l_train = zeros(n_train, n_grid_nodes, numel(sector_defs), "single");
    eta_smoothing_denominator = maskedKernelDenominator( ...
        g_sigma_operator, false(grid_size));

    fprintf("Building eta_l-partitioned CDF-mollified p_tilde and p_star_l snapshots...\n");
    t_mollify = tic;
    for i = 1:n_train
        p = reshape(double(p_cart_train(i, :)), grid_size);
        s = reshape(double(s_train(i, :)), grid_size);
        [shock_region_masks, shock_side_masks, shock_sector_indices] = detectedShockRegionMasks( ...
            sector_defs, has_shock_sector(i, :), grid_size, Yq, i, inside_airfoil);
        [p_tilde, p_star, eta, p_star_l_components, eta_l_components] = mollifyPressureCDF( ...
            p, s, g_sigma_operator, inside_airfoil, xq, Yq, dx, dy, ...
            shock_region_masks, shock_side_masks, cdf_integration_domain, ...
            eta_support_tol, eta_normalization, sector_defs(shock_sector_indices), airfoil_interior_field_mode, ...
            eta_smoothing_denominator, eta_normalization_options);

        p_tilde_train(i, :) = single(p_tilde(:)');
        p_star_train(i, :) = single(p_star(:)');
        eta_train(i, :) = single(eta(:)');
        for k = 1:min(numel(shock_sector_indices), size(p_star_l_components, 3))
            sector_idx = shock_sector_indices(k);
            if sector_idx < 1 || sector_idx > numel(sector_defs)
                continue;
            end
            p_star_l = p_star_l_components(:, :, k);
            eta_l = eta_l_components(:, :, k);
            p_star_l_train(i, :, sector_idx) = single(p_star_l(:)');
            eta_l_train(i, :, sector_idx) = single(eta_l(:)');
        end

        if mod(i, 50) == 0 || i == n_train
            fprintf("  p_tilde train %4d / %4d (elapsed %.1f s)\n", ...
                i, n_train, toc(t_mollify));
        end
    end
    fprintf("eta_l-partitioned p_tilde/p_star_l snapshot construction complete in %.1f s.\n\n", toc(t_mollify));
end
