function sector_model = buildAlignedSectorModel( ...
    aligned, Alpha_train, Mach_train, has_shock_sector, alignment_transform_gpr_options, ...
    shock_presence_gpr_options)

    if nargin < 5 || isempty(alignment_transform_gpr_options)
        alignment_transform_gpr_options = defaultAlignmentTransformGprOptions();
    end
    if nargin < 6 || isempty(shock_presence_gpr_options)
        shock_presence_gpr_options = defaultGprOptions();
    end

    sector_model = struct();
    sector_model.sector_name = aligned.sector_name;
    sector_model.base_sector_name = aligned.base_sector_name;
    sector_model.display_name = aligned.display_name;
    sector_model.color = aligned.color;
    sector_model.sector_mask = aligned.sector_mask;
    sector_model.active = aligned.n_snapshots >= 3;
    sector_model.presence_model = trainShockPresenceGprModel( ...
        Alpha_train, Mach_train, has_shock_sector, aligned.display_name, shock_presence_gpr_options);
    sector_model.X_local = aligned.X_local;
    sector_model.Y_local = aligned.Y_local;
    sector_model.field_size = size(aligned.X_local);
    sector_model.shock_domain_half_width_major_sigma = aligned.shock_domain_half_width_major_sigma;
    sector_model.alignment_transform_pca_mode = aligned.alignment_transform_pca_mode;
    sector_model.alignment_anisotropic_box = aligned.alignment_anisotropic_box;
    if isfield(aligned, "alignment_anisotropic_box_scale_mode")
        sector_model.alignment_anisotropic_box_scale_mode = aligned.alignment_anisotropic_box_scale_mode;
    else
        sector_model.alignment_anisotropic_box_scale_mode = "independent";
    end
    if isfield(aligned, "alignment_anisotropic_box_L")
        sector_model.alignment_anisotropic_box_L = aligned.alignment_anisotropic_box_L;
    elseif isfield(aligned, "alignment_anisotropic_box_ell")
        sector_model.alignment_anisotropic_box_L = aligned.alignment_anisotropic_box_ell;
    elseif isfield(aligned, "alignment_anisotropic_box_axis_scale")
        sector_model.alignment_anisotropic_box_L = aligned.alignment_anisotropic_box_axis_scale;
    else
        sector_model.alignment_anisotropic_box_L = [1, 1];
    end
    sector_model.alpha = aligned.alpha;
    sector_model.mach = aligned.mach;
    sector_model.sample_id = aligned.sample_id;
    sector_model.metadata = aligned.metadata;
    sector_model.transform_model = [];

    if aligned.n_snapshots < 3
        fprintf("Skipping %s placement GPR: only %d aligned snapshots; alignment GPR settings are unused for this sector.\n", ...
            aligned.display_name, aligned.n_snapshots);
        return;
    end

    sector_model.transform_model = trainAlignmentTransformGprModel(aligned, alignment_transform_gpr_options);
end
