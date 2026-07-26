function [aligned_field, info] = alignIndicatorFieldToPrincipalDomain( ...
    indicator, Xq, Yq, region_mask, info, X_local, Y_local, ...
    shock_domain_half_width_major_sigma, alignment_anisotropic_box, alignment_anisotropic_box_L, ...
    alignment_anisotropic_box_scale_mode)
    if nargin < 9
        alignment_anisotropic_box = false;
    end
    if nargin < 10 || isempty(alignment_anisotropic_box_L)
        alignment_anisotropic_box_L = [1, 1];
    end
    if nargin < 11 || isempty(alignment_anisotropic_box_scale_mode)
        alignment_anisotropic_box_scale_mode = "independent";
    end
    alignment_anisotropic_box_scale_mode = sanitizeAlignmentAnisotropicBoxScaleMode( ...
        alignment_anisotropic_box_scale_mode);

    indicator(~region_mask | ~isfinite(indicator)) = 0;
    indicator(indicator < 0) = 0;
    if sum(indicator(:)) <= 0
        aligned_field = [];
        info = emptyAlignmentMetadata();
        return;
    end

    % Shock-aligned-coordinate transform: evaluate the regular-grid indicator
    % interpolant at the physical image of the local normal/tangent grid.
    % For backward compatibility, minor_axis stores the normal/downstream
    % direction and major_axis stores the shock-tangent direction.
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
        local_scale = max(shock_domain_half_width_major_sigma * info.sigma_major, eps);
        x_phys = info.anchor(1) + local_scale * ...
            (X_local * info.minor_axis(1) + Y_local * info.major_axis(1));
        y_phys = info.anchor(2) + local_scale * ...
            (X_local * info.minor_axis(2) + Y_local * info.major_axis(2));
    end
    F = griddedInterpolant({Xq(:, 1), Yq(1, :)'}, indicator, "linear", "none");
    aligned_field = F(x_phys, y_phys);
    aligned_field(~isfinite(aligned_field) | aligned_field < 0) = 0;
    if ~any(aligned_field(:) > 0)
        aligned_field = [];
        info = emptyAlignmentMetadata();
        return;
    end

end
