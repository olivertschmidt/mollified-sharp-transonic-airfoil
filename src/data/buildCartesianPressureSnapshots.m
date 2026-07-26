function p_cart = buildCartesianPressureSnapshots( ...
        cartesian_dir, dataset_tag, sample_id, alpha_values, mach_values, vinf_values, ...
        p_unstructured, Mloc, raw_Vx, raw_Vy, X_raw, Y_raw, Xq, Yq, inside_airfoil, grid_label, Re, nu, ...
        airfoil_interior_field_mode)

    n_samples = size(p_unstructured, 1);
    n_grid_nodes = numel(Xq);
    p_cart = zeros(n_samples, n_grid_nodes, "single");
    if nargin < 19
        airfoil_interior_field_mode = "nearest";
    end
    airfoil_interior_field_mode = sanitizeAirfoilInteriorFieldMode(airfoil_interior_field_mode);

    fprintf("Building Cartesian true-pressure snapshots for %s data...\n", char(dataset_tag));
    t_pressure = tic;
    for i = 1:n_samples
        coordinate_scale = vinf_values(i) / (Re * nu);
        xk = X_raw(i, :) * coordinate_scale;
        yk = Y_raw(i, :) * coordinate_scale;

        Pk = loadOrBuildCartesianSample( ...
            cartesian_dir, dataset_tag, sample_id(i), alpha_values(i), mach_values(i), grid_label, ...
            xk, yk, p_unstructured(i, :), Mloc(i, :), ...
            raw_Vx(i, :), raw_Vy(i, :), ...
            Xq, Yq, Re, nu);
        Pk = applyAirfoilInteriorFieldMode(Pk, inside_airfoil, airfoil_interior_field_mode);
        p_cart(i, :) = single(Pk(:)');

        if mod(i, 50) == 0 || i == n_samples
            fprintf("  true p %s %4d / %4d (elapsed %.1f s)\n", ...
                char(dataset_tag), i, n_samples, toc(t_pressure));
        end
    end
    fprintf("True-pressure snapshot construction complete in %.1f s.\n\n", toc(t_pressure));
end
