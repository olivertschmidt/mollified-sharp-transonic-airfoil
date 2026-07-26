function sector_model = addAlignedPStarPodToSectorModel( ...
    sector_model, aligned, p_star_l_train, train_sample_id, ...
    Xq, Yq, X_local, Y_local, ...
    energy_tol, n_modes_max, gpr_options, use_surface_pressure_extended_pod, surface_pod_context)

    sector_model.p_star_pod_model = [];
    if nargin < 11 || isempty(gpr_options)
        gpr_options = defaultGprOptions();
    end
    if nargin < 12 || isempty(use_surface_pressure_extended_pod)
        use_surface_pressure_extended_pod = false;
    end
    if nargin < 13
        surface_pod_context = [];
    end
    use_surface_pressure_extended_pod = sanitizeLogicalScalar( ...
        use_surface_pressure_extended_pod, "use_surface_pressure_extended_pod");
    if aligned.n_snapshots < 3 || ~sector_model.active
        fprintf("Skipping %s aligned p_star POD-GPR: only %d aligned snapshots; p_star POD-GPR settings are unused for this sector.\n", ...
            aligned.display_name, aligned.n_snapshots);
        return;
    end

    [found, train_rows] = ismember(aligned.sample_id, train_sample_id);
    if ~all(found)
        warning("Skipping %s aligned p_star POD-GPR because some samples were not found; p_star POD-GPR settings are unused for this sector.", ...
            aligned.display_name);
        return;
    end

    fields = zeros([size(X_local), aligned.n_snapshots]);
    surface_pod_enabled = use_surface_pressure_extended_pod && ~isempty(surface_pod_context);
    surface_fields = zeros(aligned.n_snapshots, 0);
    if surface_pod_enabled
        surface_fields = zeros(aligned.n_snapshots, numel(surface_pod_context.x_sample));
    end
    for k = 1:aligned.n_snapshots
        p_star_l_phys = trainingPStarFieldForAlignedSnapshot( ...
            p_star_l_train, train_rows(k), aligned, k, size(Xq));
        if surface_pod_enabled
            surface_fields(k, :) = samplePressureFieldOnAirfoilSurface( ...
                p_star_l_phys, surface_pod_context);
        end
        fields(:, :, k) = alignPhysicalFieldToLocalGrid( ...
            p_star_l_phys, Xq, Yq, aligned.metadata(k), X_local, Y_local, ...
            aligned.shock_domain_half_width_major_sigma, aligned.alignment_anisotropic_box, ...
            aligned.alignment_anisotropic_box_L, aligned.alignment_anisotropic_box_scale_mode);
    end

    X_p_star_l = reshape(fields, [], aligned.n_snapshots)';
    X_p_star_l(~isfinite(X_p_star_l)) = 0;

    sector_model.p_star_pod_model = trainPodGprModel( ...
        X_p_star_l, [aligned.alpha, aligned.mach], energy_tol, ...
        n_modes_max, aligned.display_name + " aligned p_star", gpr_options, ...
        surface_fields, aligned.display_name + " airfoil surface p_star");
    sector_model.p_star_pod_model.field_size = size(X_local);
end
