function physical_field = evaluateAlignedFieldOnPhysicalGrid(aligned_field, sector_model, transform, Xq, Yq)
    x_local = sector_model.X_local(:, 1);
    y_local = sector_model.Y_local(1, :)';
    aligned_field(~isfinite(aligned_field)) = 0;
    F = griddedInterpolant({x_local, y_local}, aligned_field, "linear", "none");

    dX = Xq - transform.centroid(1);
    dY = Yq - transform.centroid(2);
    q_minor = dX * transform.minor_axis(1) + dY * transform.minor_axis(2);
    q_major = dX * transform.major_axis(1) + dY * transform.major_axis(2);
    alignment_anisotropic_box = alignmentAnisotropicBoxFromModel(sector_model);
    alignment_anisotropic_box_scale_mode = alignmentAnisotropicBoxScaleModeFromModel(sector_model);
    if useAnisotropicBox(transform, alignment_anisotropic_box, alignment_anisotropic_box_scale_mode)
        [L_perp, L_parallel] = anisotropicAlignmentBoxScales( ...
            transform, sector_model.shock_domain_half_width_major_sigma, ...
            alignmentAnisotropicBoxLFromModel(sector_model), ...
            alignment_anisotropic_box_scale_mode);
        x_eval = q_minor / L_perp;
        y_eval = q_major / L_parallel;
    else
        scale = max(sector_model.shock_domain_half_width_major_sigma * transform.sigma_major, eps);
        x_eval = q_minor / scale;
        y_eval = q_major / scale;
    end
    physical_field = F(x_eval, y_eval);
    physical_field(~isfinite(physical_field)) = 0;
end
