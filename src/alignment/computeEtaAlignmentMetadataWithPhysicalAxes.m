function [info, is_valid] = computeEtaAlignmentMetadataWithPhysicalAxes( ...
        s_indicator, eta_l, Xq, Yq, sector_def, alignment_axis_assignment_mode, ...
        alignment_axis_isotropy_ratio_tol, flow_ux, flow_uy, ...
        alignment_eta_power_pca_power, eta_pca_weight_mode, p_field)
    % Eta-family modes use eta_l for the final projected scale because eta_l
    % defines the CDF mollification support and the local sharp correction.
    % Candidate PCA axes come from either eta_l or eta_l.^p.

    info = emptyAlignmentMetadata();
    is_valid = false;
    eta_l = double(eta_l);
    eta_l(~isfinite(eta_l) | eta_l < 0) = 0;
    if sum(eta_l(:)) <= 0
        return;
    end
    if nargin < 8
        flow_ux = [];
    end
    if nargin < 9
        flow_uy = [];
    end
    if nargin < 10 || isempty(alignment_eta_power_pca_power)
        alignment_eta_power_pca_power = 2;
    end
    if nargin < 11 || strlength(string(eta_pca_weight_mode)) == 0
        eta_pca_weight_mode = "eta";
    end
    if nargin < 12
        p_field = [];
    end
    alignment_axis_assignment_mode = sanitizeAlignmentAxisAssignmentMode(alignment_axis_assignment_mode);
    alignment_axis_isotropy_ratio_tol = sanitizePositiveScalar( ...
        alignment_axis_isotropy_ratio_tol, "alignment_axis_isotropy_ratio_tol");
    alignment_eta_power_pca_power = sanitizePositiveScalar( ...
        alignment_eta_power_pca_power, "alignment_eta_power_pca_power");
    eta_pca_weight_mode = lower(strtrim(string(eta_pca_weight_mode)));
    if eta_pca_weight_mode == "eta_power_pca" || eta_pca_weight_mode == "powered_eta"
        eta_pca_weight_mode = "eta_power";
    end
    eta_pca_weight_mode = string(validatestring(char(eta_pca_weight_mode), {'eta', 'eta_power'}));

    if eta_pca_weight_mode == "eta_power"
        eta_pca_weights = etaPowerPcaWeights(eta_l, alignment_eta_power_pca_power);
    else
        eta_pca_weights = eta_l;
    end
    if sum(eta_pca_weights(:)) <= 0
        return;
    end
    [centroid, eta_axis_1, eta_axis_2, eta_lambda_1, eta_lambda_2] = ...
        computeWeightedPca(Xq, Yq, eta_pca_weights);
    if ~all(isfinite([centroid, eta_axis_1, eta_axis_2])) || ...
            ~(isfinite(eta_lambda_1) && eta_lambda_1 > 0)
        return;
    end

    eta_axes = [normalizeDirection(eta_axis_1, [0, 1]); ...
                normalizeDirection(eta_axis_2, [1, 0])];
    eta_lambdas = [max(eta_lambda_1, eps), max(eta_lambda_2, eps)];
    pca_eigenvalue_ratio = eta_lambdas(1) / max(eta_lambdas(2), eps);
    s_tangent_ref = [NaN, NaN];
    has_s_reference = false;
    if alignment_axis_assignment_mode == "s_reference" || ...
            alignment_axis_assignment_mode == "flow_normal"
        [s_tangent_ref, has_s_reference] = referenceTangentAxisFromIndicator( ...
            s_indicator, Xq, Yq, sector_def, centroid);
    end
    eta_power_tangent_ref = [NaN, NaN];
    has_eta_power_reference = false;
    if alignment_axis_assignment_mode == "eta_power"
        if eta_pca_weight_mode == "eta_power"
            eta_power_tangent_ref = orientAssignedTangentAxis(eta_axes(1, :), sector_def, centroid);
            has_eta_power_reference = all(isfinite(eta_power_tangent_ref));
        else
            [eta_power_tangent_ref, has_eta_power_reference] = referenceEtaPowerTangentAxis( ...
                eta_l, Xq, Yq, sector_def, centroid, alignment_eta_power_pca_power);
        end
    end
    [flow_normal_ref, has_flow_reference, flow_reference_source] = ...
        referenceFlowNormalAxisFromFields(flow_ux, flow_uy, eta_l, s_indicator, Xq, Yq, centroid);
    [pstar_normal_ref, has_pstar_reference, pstar_reference_source, ...
        pstar_plus_centroid, pstar_minus_centroid] = ...
        referencePstarSignNormalAxis(p_field, eta_l, Xq, Yq, centroid);

    axis_degenerate = false;
    axis_swap_detected = false;

    switch alignment_axis_assignment_mode
        case "variance_order"
            tangent_axis = eta_axes(1, :);
            normal_axis = normalAxisFromTangent(tangent_axis);
            axis_assignment_mode = "variance_order";
            axis_reference = "eta_covariance_major";
        case "streamwise_normal"
            [~, normal_idx] = max(abs(eta_axes(:, 1)));
            tangent_idx = 3 - normal_idx;
            normal_axis = orientVectorByXSign(eta_axes(normal_idx, :), 1);
            tangent_axis = tangentAxisFromNormal(normal_axis, sector_def, centroid);
            axis_assignment_mode = "streamwise_normal";
            axis_reference = "cartesian_x_normal";
            axis_swap_detected = tangent_idx ~= 1;
        case "geometric"
            [~, normal_idx] = max(abs(eta_axes(:, 1)));
            tangent_idx = 3 - normal_idx;
            normal_axis = orientVectorByXSign(eta_axes(normal_idx, :), 1);
            tangent_axis = orientAssignedTangentAxis(eta_axes(tangent_idx, :), sector_def, centroid);
            axis_assignment_mode = "geometric";
            axis_reference = "cartesian_x_centerline";
            axis_swap_detected = normal_idx ~= 2;
        case "flow_normal"
            if has_flow_reference && pca_eigenvalue_ratio <= alignment_axis_isotropy_ratio_tol
                normal_axis = flow_normal_ref;
                tangent_axis = tangentAxisFromNormal(normal_axis, sector_def, centroid);
                axis_assignment_mode = "flow_reference_eta_degenerate";
                axis_reference = flow_reference_source;
                axis_degenerate = true;
            elseif has_flow_reference
                [~, normal_idx] = max(abs(eta_axes * flow_normal_ref(:)));
                normal_axis = orientVectorToReference(eta_axes(normal_idx, :), flow_normal_ref);
                tangent_axis = tangentAxisFromNormal(normal_axis, sector_def, centroid);
                axis_assignment_mode = "eta_candidate_flow_normal";
                axis_reference = flow_reference_source;
                axis_swap_detected = normal_idx ~= 2;
            elseif has_s_reference && pca_eigenvalue_ratio <= alignment_axis_isotropy_ratio_tol
                tangent_axis = s_tangent_ref;
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "flow_normal_s_reference_eta_degenerate_fallback";
                axis_reference = "s_major";
                axis_degenerate = true;
            elseif has_s_reference
                [~, tangent_idx] = max(abs(eta_axes * s_tangent_ref(:)));
                tangent_axis = orientAssignedTangentAxis(eta_axes(tangent_idx, :), sector_def, centroid);
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "flow_normal_s_reference_fallback";
                axis_reference = "s_major";
                axis_swap_detected = tangent_idx ~= 1;
            else
                tangent_axis = orientAssignedTangentAxis(eta_axes(1, :), sector_def, centroid);
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "flow_normal_eta_pca_fallback";
                axis_reference = "none";
            end
        case "pstar_sign"
            flow_normal_ref = pstar_normal_ref;
            flow_reference_source = pstar_reference_source;
            if has_pstar_reference && pca_eigenvalue_ratio <= alignment_axis_isotropy_ratio_tol
                normal_axis = pstar_normal_ref;
                tangent_axis = tangentAxisFromNormal(normal_axis, sector_def, centroid);
                axis_assignment_mode = "pstar_sign_reference_eta_degenerate";
                axis_reference = pstar_reference_source;
                axis_degenerate = true;
            elseif has_pstar_reference
                [~, normal_idx] = max(abs(eta_axes * pstar_normal_ref(:)));
                normal_axis = orientVectorToReference(eta_axes(normal_idx, :), pstar_normal_ref);
                tangent_axis = tangentAxisFromNormal(normal_axis, sector_def, centroid);
                axis_assignment_mode = "eta_candidate_pstar_sign";
                axis_reference = pstar_reference_source;
                axis_swap_detected = normal_idx ~= 2;
            else
                tangent_axis = orientAssignedTangentAxis(eta_axes(1, :), sector_def, centroid);
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "pstar_sign_eta_pca_fallback";
                axis_reference = "none";
            end
        case "eta_power"
            if has_eta_power_reference && pca_eigenvalue_ratio <= alignment_axis_isotropy_ratio_tol
                tangent_axis = eta_power_tangent_ref;
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "eta_power_reference_eta_degenerate";
                axis_reference = "eta_power_major";
                axis_degenerate = true;
            elseif has_eta_power_reference
                [~, tangent_idx] = max(abs(eta_axes * eta_power_tangent_ref(:)));
                tangent_axis = eta_axes(tangent_idx, :);
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "eta_candidate_eta_power_reference";
                axis_reference = "eta_power_major";
                axis_swap_detected = tangent_idx ~= 1;
            else
                tangent_axis = eta_axes(1, :);
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "eta_power_reference_fallback";
                axis_reference = "none";
            end
        otherwise
            if has_s_reference && pca_eigenvalue_ratio <= alignment_axis_isotropy_ratio_tol
                tangent_axis = s_tangent_ref;
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "s_reference_eta_degenerate";
                axis_reference = "s_major";
                axis_degenerate = true;
            elseif has_s_reference
                [~, tangent_idx] = max(abs(eta_axes * s_tangent_ref(:)));
                tangent_axis = eta_axes(tangent_idx, :);
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "eta_candidate_s_reference";
                axis_reference = "s_major";
                axis_swap_detected = tangent_idx ~= 1;
            else
                tangent_axis = eta_axes(1, :);
                normal_axis = normalAxisFromTangent(tangent_axis);
                axis_assignment_mode = "eta_pca_fallback";
                axis_reference = "none";
            end
    end

    if alignment_axis_assignment_mode ~= "flow_normal" && ...
            alignment_axis_assignment_mode ~= "streamwise_normal" && ...
            alignment_axis_assignment_mode ~= "geometric" && ...
            alignment_axis_assignment_mode ~= "pstar_sign"
        tangent_axis = orientAssignedTangentAxis(tangent_axis, sector_def, centroid);
        normal_axis = normalAxisFromTangent(tangent_axis);
    else
        normal_axis = normalizeDirection(normal_axis, [1, 0]);
        tangent_axis = normalizeDirection(tangent_axis, [0, 1]);
    end
    [lambda_tangent, lambda_normal] = computeAxisMoments( ...
        eta_l, Xq, Yq, centroid, tangent_axis, normal_axis);
    sigma_tangent = sqrt(lambda_tangent);

    info.centroid = centroid;
    info.anchor = centroid;
    info.major_axis = tangent_axis;
    info.minor_axis = normal_axis;
    info.lambda_major = lambda_tangent;
    info.lambda_minor = lambda_normal;
    info.sigma_major = sigma_tangent;
    info.sigma_minor = sqrt(lambda_normal);
    info.tangent_axis = tangent_axis;
    info.normal_axis = normal_axis;
    info.lambda_tangent = lambda_tangent;
    info.lambda_normal = lambda_normal;
    info.sigma_tangent = sigma_tangent;
    info.sigma_normal = info.sigma_minor;
    info.axis_assignment_mode = axis_assignment_mode;
    info.axis_reference = axis_reference;
    info.axis_swap_detected = axis_swap_detected;
    info.axis_degenerate = axis_degenerate;
    info.pca_eigenvalue_ratio = pca_eigenvalue_ratio;
    info.flow_reference_axis = flow_normal_ref;
    info.flow_reference_source = flow_reference_source;
    if alignment_axis_assignment_mode == "pstar_sign" && has_pstar_reference
        info.pstar_plus_centroid = pstar_plus_centroid;
        info.pstar_minus_centroid = pstar_minus_centroid;
        info.pstar_lobe_source = pstar_reference_source;
        info.lobe_separation = norm(pstar_plus_centroid - pstar_minus_centroid);
    end
    info.display_name = sector_def.display_name;
    is_valid = all(isfinite([centroid, tangent_axis, normal_axis])) && ...
        isfinite(sigma_tangent) && sigma_tangent > 0;
end
