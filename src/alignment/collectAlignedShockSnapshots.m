function aligned = collectAlignedShockSnapshots( ...
    s_train, p_cart_train, p_star_l_train, eta_l_train, flow_ux_train, flow_uy_train, ...
    alignment_transform_pca_mode, alignment_axis_assignment_mode, ...
    alignment_axis_isotropy_ratio_tol, alignment_eta_power_pca_power, ...
    pstar_zero_line_threshold, alignment_anisotropic_box, alignment_anisotropic_box_L, ...
    alignment_anisotropic_box_scale_mode, Alpha_train, Mach_train, sample_id, Xq, Yq, ...
    region_mask, has_shock_samples, sector_def, X_local, Y_local, ...
    shock_domain_half_width_major_sigma)

    n_candidates = sum(has_shock_samples);
    metadata = repmat(emptyAlignmentMetadata(), n_candidates, 1);
    alpha = zeros(n_candidates, 1);
    mach = zeros(n_candidates, 1);
    samples = zeros(n_candidates, 1);

    count = 0;
    alignment_transform_pca_mode = sanitizeAlignmentTransformPcaMode(alignment_transform_pca_mode);
    alignment_axis_assignment_mode = sanitizeAlignmentAxisAssignmentMode(alignment_axis_assignment_mode);
    alignment_axis_isotropy_ratio_tol = sanitizePositiveScalar( ...
        alignment_axis_isotropy_ratio_tol, "alignment_axis_isotropy_ratio_tol");
    alignment_eta_power_pca_power = sanitizePositiveScalar( ...
        alignment_eta_power_pca_power, "alignment_eta_power_pca_power");
    pstar_zero_line_threshold = sanitizePositiveScalar( ...
        pstar_zero_line_threshold, "pstar_zero_line_threshold");
    alignment_anisotropic_box = resolveAlignmentAnisotropicBox( ...
        alignment_anisotropic_box, alignment_transform_pca_mode);
    alignment_anisotropic_box_L = sanitizeAlignmentAnisotropicBoxL( ...
        alignment_anisotropic_box_L);
    alignment_anisotropic_box_scale_mode = sanitizeAlignmentAnisotropicBoxScaleMode( ...
        alignment_anisotropic_box_scale_mode);
    for i = 1:size(s_train, 1)
        if ~has_shock_samples(i)
            continue;
        end

        s_i = reshape(double(s_train(i, :)), size(Xq));
        sample_region_mask = sectorRegionMaskForSample(sector_def, i, region_mask);
        s_i(~sample_region_mask | ~isfinite(s_i) | s_i < 0) = 0;
        eta_l_i = etaLComponentForSample( ...
            eta_l_train, i, Xq, sample_region_mask, sector_def);
        [flow_ux_i, flow_uy_i] = flowFieldsForTrainingSample( ...
            flow_ux_train, flow_uy_train, i, Xq);
        p_i = pressureFieldForTrainingSample( ...
            p_cart_train, i, Xq, sample_region_mask);
        p_star_l_i = pStarLFieldForTrainingSample( ...
            p_star_l_train, i, Xq, sample_region_mask, sector_def);
        [info, is_valid] = alignmentMetadataForMode( ...
            s_i, eta_l_i, Xq, Yq, sector_def, ...
            alignment_transform_pca_mode, alignment_axis_assignment_mode, ...
            alignment_axis_isotropy_ratio_tol, alignment_eta_power_pca_power, ...
            flow_ux_i, flow_uy_i, p_i, p_star_l_i, sample_region_mask, ...
            pstar_zero_line_threshold);
        if ~is_valid
            continue;
        end
        validation_indicator = alignmentValidationIndicator( ...
            s_i, eta_l_i, p_star_l_i, alignment_transform_pca_mode);
        [aligned_field, info] = alignIndicatorFieldToPrincipalDomain( ...
            validation_indicator, Xq, Yq, sample_region_mask, info, X_local, Y_local, ...
            shock_domain_half_width_major_sigma, alignment_anisotropic_box, ...
            alignment_anisotropic_box_L, alignment_anisotropic_box_scale_mode);
        if isempty(aligned_field)
            continue;
        end

        if ~any(aligned_field(:) > 0)
            continue;
        end
        count = count + 1;
        metadata(count) = info;
        alpha(count) = Alpha_train(i);
        mach(count) = Mach_train(i);
        samples(count) = sample_id(i);
    end

    metadata = metadata(1:count);
    alpha = alpha(1:count);
    mach = mach(1:count);
    samples = samples(1:count);

    aligned = struct();
    aligned.alpha = alpha;
    aligned.mach = mach;
    aligned.sample_id = samples;
    aligned.metadata = metadata;
    aligned.sector_name = sector_def.name;
    aligned.base_sector_name = sector_def.base_name;
    aligned.display_name = sector_def.display_name;
    aligned.color = sector_def.color;
    aligned.sector_mask = logical(region_mask);
    aligned.X_local = X_local;
    aligned.Y_local = Y_local;
    aligned.shock_domain_half_width_major_sigma = shock_domain_half_width_major_sigma;
    aligned.alignment_transform_pca_mode = alignment_transform_pca_mode;
    aligned.alignment_anisotropic_box = alignment_anisotropic_box;
    aligned.alignment_anisotropic_box_L = alignment_anisotropic_box_L;
    aligned.alignment_anisotropic_box_scale_mode = alignment_anisotropic_box_scale_mode;
    aligned.n_snapshots = count;
end
