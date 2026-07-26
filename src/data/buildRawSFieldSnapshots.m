function [s_train, p_cart_train, flow_ux_train, flow_uy_train, diagnostics] = buildRawSFieldSnapshots( ...
        cartesian_dir, train_sample_id, Alpha_train, Mach_train, Vinf_train, ...
        p_unstructured_train, Mloc_train, raw_Vx_train, raw_Vy_train, X_train_raw, Y_train_raw, ...
        Xq, Yq, dx, dy, inside_airfoil, grid_label, Re, nu, ...
        mach_gate_center, mach_gate_width, p_scale_floor_rel, ...
        airfoil_interior_field_mode, shock_ref_fraction, s_floor)

    n_train = size(p_unstructured_train, 1);
    n_grid_nodes = numel(Xq);
    airfoil_interior_field_mode = sanitizeAirfoilInteriorFieldMode(airfoil_interior_field_mode);

    fprintf("Building Cartesian p and raw shock-indicator s snapshots...\n");
    t_s = tic;
    s_score_train = zeros(n_train, n_grid_nodes, "single");
    p_cart_train = zeros(n_train, n_grid_nodes, "single");
    flow_ux_train = zeros(n_train, n_grid_nodes, "single");
    flow_uy_train = zeros(n_train, n_grid_nodes, "single");

    for i = 1:n_train
        coordinate_scale = Vinf_train(i) / (Re * nu);
        xk = X_train_raw(i, :) * coordinate_scale;
        yk = Y_train_raw(i, :) * coordinate_scale;

        [Pk, Mk, raw_Vxk, raw_Vyk] = loadOrBuildCartesianSample( ...
            cartesian_dir, "CC", train_sample_id(i), Alpha_train(i), Mach_train(i), grid_label, ...
            xk, yk, p_unstructured_train(i, :), Mloc_train(i, :), ...
            raw_Vx_train(i, :), raw_Vy_train(i, :), ...
            Xq, Yq, Re, nu);

        Pk_for_score = applyAirfoilInteriorFieldMode(Pk, inside_airfoil, airfoil_interior_field_mode);
        Mk_for_score = applyAirfoilInteriorFieldMode(Mk, inside_airfoil, airfoil_interior_field_mode);
        raw_Vxk = applyAirfoilInteriorFieldMode( ...
            raw_Vxk, inside_airfoil, airfoil_interior_field_mode);
        raw_Vyk = applyAirfoilInteriorFieldMode( ...
            raw_Vyk, inside_airfoil, airfoil_interior_field_mode);
        [velocity_x, velocity_y] = adaptRAE2822Velocity(raw_Vxk, raw_Vyk);

        s_score = computeShockIndicatorScore( ...
            Pk_for_score, Mk_for_score, velocity_x, velocity_y, dx, dy, ...
            inside_airfoil, mach_gate_center, mach_gate_width, ...
            p_scale_floor_rel);
        s_score_train(i, :) = single(s_score(:)');
        [flow_ux, flow_uy] = normalizedFlowDirection( ...
            velocity_x, velocity_y, inside_airfoil);
        flow_ux_train(i, :) = single(flow_ux(:)');
        flow_uy_train(i, :) = single(flow_uy(:)');
        Pk = applyAirfoilInteriorFieldMode(Pk, inside_airfoil, airfoil_interior_field_mode);
        p_cart_train(i, :) = single(Pk(:)');

        if mod(i, 50) == 0 || i == n_train
            fprintf("  raw s train %4d / %4d (elapsed %.1f s)\n", i, n_train, toc(t_s));
        end
    end

    s_score_valid = s_score_train(:, ~inside_airfoil(:));
    s_score_max = double(max(s_score_valid, [], "all", "omitnan"));
    if ~(isfinite(s_score_max) && s_score_max > 0)
        shock_ref = 1;
    else
        shock_ref = shock_ref_fraction * s_score_max;
    end
    shock_ref = max(shock_ref, eps);

    fprintf("Using s-reference value %.6g (%.0f%% of training s-score max %.6g).\n", ...
        shock_ref, 100 * shock_ref_fraction, s_score_max);
    fprintf("Building thresholded s snapshots for alignment/PCA...\n");

    s_train = zeros(n_train, n_grid_nodes, "single");
    for i = 1:n_train
        s_score = reshape(double(s_score_train(i, :)), size(Xq));
        s_i = normalizeRawSField( ...
            s_score, shock_ref, s_floor, inside_airfoil);
        s_train(i, :) = single(s_i(:)');
    end

    fprintf("Raw s-field construction complete in %.1f s.\n", toc(t_s));
    diagnostics = struct( ...
        "raw_score", s_score_train, ...
        "reference_value", shock_ref, ...
        "maximum_score", s_score_max);
end
