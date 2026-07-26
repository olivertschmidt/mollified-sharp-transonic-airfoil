function transform = predictAlignmentTransform(transform_model, alpha, mach)
    values = zeros(1, numel(transform_model.descriptor_names));
    for j = 1:numel(transform_model.descriptor_names)
        values(j) = predict(transform_model.gpr_models{j}, [alpha, mach]);
    end

    lambda_major = max(exp(values(3)), eps);
    lambda_minor = max(exp(values(4)), eps);
    centroid = values(1:2);
    major_axis = majorAxisFromTransformDescriptor(transform_model.descriptor_names, values);
    major_axis = normalizeDirection(major_axis, [0, 1]);
    % major_axis is interpreted as the shock-tangent direction; the orthogonal
    % minor_axis is reconstructed below.
    if isfield(transform_model, "outward_y_sign") && isfinite(transform_model.outward_y_sign)
        outward_y_sign = transform_model.outward_y_sign;
    else
        outward_y_sign = shockSectorOutwardYSign(transform_model, centroid(2));
    end
    if ~(isfinite(outward_y_sign) && outward_y_sign ~= 0)
        outward_y_sign = shockSectorOutwardYSign(transform_model, centroid(2));
    end
    major_axis = orientVectorByYSign(major_axis, outward_y_sign);
    minor_axis = [major_axis(2), -major_axis(1)];
    minor_axis = orientVectorByXSign(minor_axis, 1);

    transform = struct();
    transform.centroid = centroid;
    transform.anchor = transform.centroid;
    transform.lambda_major = lambda_major;
    transform.lambda_minor = lambda_minor;
    transform.sigma_major = sqrt(lambda_major);
    transform.sigma_minor = sqrt(lambda_minor);
    transform.major_axis = major_axis;
    transform.minor_axis = minor_axis;
    transform.tangent_axis = major_axis;
    transform.normal_axis = minor_axis;
    transform.lambda_tangent = lambda_major;
    transform.lambda_normal = lambda_minor;
    transform.sigma_tangent = sqrt(lambda_major);
    transform.sigma_normal = sqrt(lambda_minor);
    transform.axis_assignment_mode = "gpr_predicted_tangent_axis";
    if isfield(transform_model, "axis_reference") && string(transform_model.axis_reference) == "pstar_zero_line"
        transform.axis_reference = "pstar_zero_line";
    else
        transform.axis_reference = "gpr_predicted";
    end
    transform.axis_swap_detected = false;
    transform.axis_degenerate = false;
    transform.pca_eigenvalue_ratio = NaN;
    transform.flow_reference_axis = [NaN, NaN];
    transform.flow_reference_source = "gpr_predicted_no_flow_field";
    transform.lobe_segment_angle = NaN;
    transform.lobe_mass_ratio = NaN;
    transform.lobe_separation = NaN;
    [transform.pstar_plus_centroid, transform.pstar_minus_centroid] = ...
        pstarLobeCentroidsFromTransformDescriptor(transform_model.descriptor_names, values);
    lobe_centroid_values = [transform.pstar_plus_centroid(:); transform.pstar_minus_centroid(:)];
    if all(isfinite(lobe_centroid_values))
        transform.pstar_lobe_source = "gpr_predicted";
        transform.lobe_separation = norm(transform.pstar_plus_centroid - transform.pstar_minus_centroid);
    else
        transform.pstar_lobe_source = "";
    end
    transform.sector_name = transform_model.sector_name;
    if isfield(transform_model, "base_sector_name")
        transform.base_sector_name = transform_model.base_sector_name;
    else
        transform.base_sector_name = transform_model.sector_name;
    end
    transform.display_name = transform_model.display_name;
end
