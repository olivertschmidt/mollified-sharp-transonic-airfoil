function transform_model = trainAlignmentTransformGprModel(aligned, options)
    if nargin < 2 || isempty(options)
        options = defaultAlignmentTransformGprOptions();
    end

    descriptor_names = ["centroid_x", "centroid_y", ...
        "log_lambda_major", "log_lambda_minor", ...
        "major_axis_cos2theta", "major_axis_sin2theta"];
    descriptor_values = alignmentDescriptorsFromMetadata(aligned.metadata);
    valid = all(isfinite(descriptor_values), 2);
    lobe_descriptor_names = ["pstar_plus_centroid_x", "pstar_plus_centroid_y", ...
        "pstar_minus_centroid_x", "pstar_minus_centroid_y"];
    lobe_descriptor_values = pstarLobeCentroidDescriptorsFromMetadata(aligned.metadata);
    lobe_valid = all(isfinite(lobe_descriptor_values), 2);
    if sum(valid & lobe_valid) >= 3
        descriptor_names = [descriptor_names, lobe_descriptor_names];
        descriptor_values = [descriptor_values, lobe_descriptor_values];
        valid = all(isfinite(descriptor_values), 2);
    end
    if sum(valid) < 3
        error("Need at least three valid %s alignment transforms for GPR.", aligned.display_name);
    end

    fprintf("Training %s alignment-transform GPR on %d snapshots.\n", ...
        aligned.display_name, sum(valid));
    fprintf("  %s\n", alignmentTransformGprOptionsLabel(options));
    params = [aligned.alpha(valid), aligned.mach(valid)];
    values = descriptor_values(valid, :);
    gpr_models = cell(1, numel(descriptor_names));
    for j = 1:numel(descriptor_names)
        gpr_models{j} = fitConfiguredGpr(params, values(:, j), options);
    end

    transform_model = struct();
    transform_model.sector_name = aligned.sector_name;
    transform_model.base_sector_name = aligned.base_sector_name;
    transform_model.display_name = aligned.display_name;
    transform_model.descriptor_names = descriptor_names;
    transform_model.gpr_models = gpr_models;
    transform_model.training_params = params;
    transform_model.training_descriptor_values = values;
    transform_model.gpr_options = options;
    transform_model.axis_semantics = "major_axis_is_physical_tangent";
    transform_model.outward_y_sign = shockSectorOutwardYSign(aligned.base_sector_name, NaN);
    axis_references = string({aligned.metadata(valid).axis_reference});
    if any(axis_references == "pstar_zero_line")
        transform_model.axis_reference = "pstar_zero_line";
    else
        transform_model.axis_reference = "gpr_predicted";
    end
end
