function aligned_field = alignPhysicalFieldToLocalGrid( ...
    physical_field, Xq, Yq, info, X_local, Y_local, shock_domain_half_width_major_sigma, ...
    alignment_anisotropic_box, alignment_anisotropic_box_L, alignment_anisotropic_box_scale_mode)
    if nargin < 8
        alignment_anisotropic_box = false;
    end
    if nargin < 9 || isempty(alignment_anisotropic_box_L)
        alignment_anisotropic_box_L = [1, 1];
    end
    if nargin < 10 || isempty(alignment_anisotropic_box_scale_mode)
        alignment_anisotropic_box_scale_mode = "independent";
    end
    alignment_anisotropic_box_scale_mode = sanitizeAlignmentAnisotropicBoxScaleMode( ...
        alignment_anisotropic_box_scale_mode);

    x_nodes = Xq(:, 1);
    y_nodes = Yq(1, :)';
    physical_field(~isfinite(physical_field)) = 0;
    F = griddedInterpolant({x_nodes, y_nodes}, physical_field, "linear", "none");

    % X_local runs along the shock-normal/downstream axis and Y_local runs along the
    % shock-tangent axis in the default physical axis assignment. Field names
    % remain minor_axis/major_axis for backward compatibility.
    if useAnisotropicBox(info, alignment_anisotropic_box, alignment_anisotropic_box_scale_mode)
        [L_perp, L_parallel] = anisotropicAlignmentBoxScales( ...
            info, shock_domain_half_width_major_sigma, alignment_anisotropic_box_L, ...
            alignment_anisotropic_box_scale_mode);
        x_phys = info.anchor(1) + ...
            L_perp * X_local * info.minor_axis(1) + ...
            L_parallel * Y_local * info.major_axis(1);
        y_phys = info.anchor(2) + ...
            L_perp * X_local * info.minor_axis(2) + ...
            L_parallel * Y_local * info.major_axis(2);
    else
        scale = max(shock_domain_half_width_major_sigma * info.sigma_major, eps);
        x_phys = info.anchor(1) + scale * ...
            (X_local * info.minor_axis(1) + Y_local * info.major_axis(1));
        y_phys = info.anchor(2) + scale * ...
            (X_local * info.minor_axis(2) + Y_local * info.major_axis(2));
    end

    aligned_field = F(x_phys, y_phys);
    aligned_field(~isfinite(aligned_field)) = 0;
end
