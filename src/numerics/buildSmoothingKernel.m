function g_sigma_operator = buildSmoothingKernel(kernel_name, reference_sigma_cells)
    kernel_name = string(validatestring(char(kernel_name), ...
        {'wendland_c4', 'gaussian', 'super_gaussian_p4', 'super_gaussian_p6', 'tukey_flat_top'}));
    if ~(isscalar(reference_sigma_cells) && isnumeric(reference_sigma_cells) && ...
            isfinite(reference_sigma_cells) && reference_sigma_cells > 0)
        error("sigma must map to a positive finite number of Cartesian cells.");
    end

    switch string(kernel_name)
        case "wendland_c4"
            % Wendland C4 in 2D: phi(r) = (1-r)^6_+ (35 r^2 + 18 r + 3).
            % The support radius is chosen on the discrete grid so the
            % kernel's radial second moment matches a 2-D Gaussian:
            % E[r^2] = 2 sigma^2.
            support_radius_cells = wendlandC4SupportRadiusForMoment(reference_sigma_cells);
            kernel = wendlandC4Kernel(support_radius_cells);
            display_name = "compact Wendland C4";
        case "gaussian"
            support_radius_cells = 4 * reference_sigma_cells;
            radius_cells = max(1, ceil(support_radius_cells));
            [I, J] = ndgrid(-radius_cells:radius_cells, -radius_cells:radius_cells);
            kernel = exp(-(I.^2 + J.^2) / (2 * reference_sigma_cells^2));
            display_name = "truncated Gaussian";
        case {"super_gaussian_p4", "super_gaussian_p6"}
            if kernel_name == "super_gaussian_p4"
                order = 4;
            else
                order = 6;
            end
            moment_factor = superGaussianAxisMomentFactor(order);
            effective_sigma_cells = reference_sigma_cells / sqrt(moment_factor);
            support_radius_cells = 4 * effective_sigma_cells;
            radius_cells = max(1, ceil(support_radius_cells));
            [I, J] = ndgrid(-radius_cells:radius_cells, -radius_cells:radius_cells);
            rho = hypot(I, J) / effective_sigma_cells;
            kernel = exp(-0.5 * rho.^order);
            display_name = sprintf("truncated super-Gaussian p=%d", order);
        case "tukey_flat_top"
            plateau_fraction = 0.4;
            support_radius_cells = tukeyFlatTopSupportRadiusForMoment( ...
                reference_sigma_cells, plateau_fraction);
            kernel = tukeyFlatTopKernel(support_radius_cells, plateau_fraction);
            display_name = sprintf("compact Tukey flat-top a=%.2g", plateau_fraction);
    end

    kernel = normalizeDiscreteKernel(kernel);
    g_sigma_operator = struct();
    g_sigma_operator.name = string(kernel_name);
    g_sigma_operator.display_name = display_name;
    g_sigma_operator.reference_sigma_cells = reference_sigma_cells;
    g_sigma_operator.support_radius_cells = support_radius_cells;
    g_sigma_operator.kernel = kernel;
    g_sigma_operator.radial_second_moment_cells = discreteKernelRadialSecondMoment(kernel);
end
