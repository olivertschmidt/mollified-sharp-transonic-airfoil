function handles = plotPhysicalTransformBoxes(ax, model, transforms)
    handles = gobjects(0);
    alignment_anisotropic_box = alignmentAnisotropicBoxFromModel(model);
    for k = 1:min(numel(transforms), numel(model.sector_models))
        transform = transforms(k);
        if isfield(transform, "has_shock") && ~transform.has_shock
            continue;
        end
        if ~all(isfinite(transform.centroid)) || ~all(isfinite(transform.major_axis)) || ...
                ~all(isfinite(transform.minor_axis)) || ~(isfinite(transform.sigma_major) && transform.sigma_major > 0)
            continue;
        end

        sector_model = model.sector_models{k};
        x_local = sector_model.X_local(:, 1);
        y_local = sector_model.Y_local(1, :)';
        x_bounds = [min(x_local), max(x_local), max(x_local), min(x_local), min(x_local)];
        y_bounds = [min(y_local), min(y_local), max(y_local), max(y_local), min(y_local)];
        % Local box coordinates use x_bounds along the streamwise/normal axis
        % and y_bounds along the shock-tangent axis in the default v2 mode.
        alignment_anisotropic_box_scale_mode = alignmentAnisotropicBoxScaleModeFromModel(sector_model);
        if useAnisotropicBox(transform, alignment_anisotropic_box, alignment_anisotropic_box_scale_mode)
            [L_perp, L_parallel] = anisotropicAlignmentBoxScales( ...
                transform, sector_model.shock_domain_half_width_major_sigma, ...
                alignmentAnisotropicBoxLFromModel(sector_model), ...
                alignment_anisotropic_box_scale_mode);
            x_box = transform.centroid(1) + ...
                L_perp * x_bounds * transform.minor_axis(1) + ...
                L_parallel * y_bounds * transform.major_axis(1);
            y_box = transform.centroid(2) + ...
                L_perp * x_bounds * transform.minor_axis(2) + ...
                L_parallel * y_bounds * transform.major_axis(2);
        else
            scale = max(sector_model.shock_domain_half_width_major_sigma * transform.sigma_major, eps);
            x_box = transform.centroid(1) + scale * ...
                (x_bounds * transform.minor_axis(1) + y_bounds * transform.major_axis(1));
            y_box = transform.centroid(2) + scale * ...
                (x_bounds * transform.minor_axis(2) + y_bounds * transform.major_axis(2));
        end
        color = sectorDisplayColor(model, k);
        handles = [handles; plot(ax, x_box, y_box, "-", ...
            "Color", color, "LineWidth", 0.6, ...
            "DisplayName", transformDescriptorDisplayName("omega", model, k), ...
            "Tag", "shock_geometry_annotation")]; %#ok<AGROW>
    end
end
