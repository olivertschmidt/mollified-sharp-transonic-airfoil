function [e_major, e_minor, lambda_major, lambda_minor, axis_assignment_mode, ...
        axis_reference, axis_swap_detected] = assignAlignmentAxes( ...
        pca_axis_1, pca_axis_2, pca_lambda_1, pca_lambda_2, ...
        sector_def, centroid, alignment_axis_assignment_mode, ...
        flow_normal_ref, has_flow_reference, flow_reference_source, ...
        eta_power_tangent_ref, has_eta_power_reference)
    % Generic assignment for non-eta-family transform modes. s_reference
    % reduces to variance ordering here because no separate thin indicator is
    % available; eta_power can still use eta_l.^p as an external reference.
    if nargin < 8
        flow_normal_ref = [NaN, NaN];
    end
    if nargin < 9
        has_flow_reference = false;
    end
    if nargin < 10 || strlength(string(flow_reference_source)) == 0
        flow_reference_source = "none";
    end
    if nargin < 11
        eta_power_tangent_ref = [NaN, NaN];
    end
    if nargin < 12
        has_eta_power_reference = false;
    end
    alignment_axis_assignment_mode = sanitizeAlignmentAxisAssignmentMode(alignment_axis_assignment_mode);
    if alignment_axis_assignment_mode == "s_reference"
        alignment_axis_assignment_mode = "variance_order";
    end
    pca_axes = [normalizeDirection(pca_axis_1, [0, 1]); ...
                normalizeDirection(pca_axis_2, [1, 0])];
    pca_lambdas = [max(pca_lambda_1, eps), max(pca_lambda_2, eps)];

    switch alignment_axis_assignment_mode
        case "flow_normal"
            if has_flow_reference
                [~, normal_idx] = max(abs(pca_axes * flow_normal_ref(:)));
                tangent_idx = 3 - normal_idx;
                e_minor = orientVectorToReference(pca_axes(normal_idx, :), flow_normal_ref);
                e_major = tangentAxisFromNormal(e_minor, sector_def, centroid);
                axis_assignment_mode = "flow_normal";
                axis_reference = flow_reference_source;
                axis_swap_detected = normal_idx ~= 2;
                lambda_major = pca_lambdas(tangent_idx);
                lambda_minor = pca_lambdas(normal_idx);
                return;
            else
                [~, normal_idx] = max(abs(pca_axes(:, 1)));
                tangent_idx = 3 - normal_idx;
                axis_assignment_mode = "flow_normal_streamwise_fallback";
                axis_reference = "cartesian_x_normal";
            end
        case "streamwise_normal"
            [~, normal_idx] = max(abs(pca_axes(:, 1)));
            tangent_idx = 3 - normal_idx;
            axis_assignment_mode = "streamwise_normal";
            axis_reference = "cartesian_x_normal";
        case "geometric"
            [~, normal_idx] = max(abs(pca_axes(:, 1)));
            tangent_idx = 3 - normal_idx;
            axis_assignment_mode = "geometric";
            axis_reference = "cartesian_x_centerline";
        case "eta_power"
            if has_eta_power_reference
                [~, tangent_idx] = max(abs(pca_axes * eta_power_tangent_ref(:)));
                normal_idx = 3 - tangent_idx;
                axis_assignment_mode = "eta_power_reference";
                axis_reference = "eta_power_major";
            else
                tangent_idx = 1;
                normal_idx = 2;
                axis_assignment_mode = "eta_power_reference_fallback";
                axis_reference = "none";
            end
        otherwise
            tangent_idx = 1;
            normal_idx = 2;
            axis_assignment_mode = "variance_order";
            axis_reference = "covariance_major";
    end

    e_minor = pca_axes(normal_idx, :);
    e_major = pca_axes(tangent_idx, :);
    lambda_major = pca_lambdas(tangent_idx);
    lambda_minor = pca_lambdas(normal_idx);
    axis_swap_detected = tangent_idx ~= 1;

    if alignment_axis_assignment_mode == "flow_normal" || ...
            alignment_axis_assignment_mode == "streamwise_normal" || ...
            alignment_axis_assignment_mode == "geometric"
        e_minor = orientVectorByXSign(e_minor, 1);
        if alignment_axis_assignment_mode == "geometric"
            e_major = orientAssignedTangentAxis(e_major, sector_def, centroid);
        else
            e_major = tangentAxisFromNormal(e_minor, sector_def, centroid);
        end
    else
        e_major = orientAssignedTangentAxis(e_major, sector_def, centroid);
        e_minor = normalAxisFromTangent(e_major);
    end
end
