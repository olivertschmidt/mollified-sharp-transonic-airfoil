function [info, is_valid] = computeAlignmentMetadataForIndicator( ...
    indicator, Xq, Yq, sector_def, alignment_axis_assignment_mode, flow_ux, flow_uy, ...
    eta_power_reference_indicator, alignment_eta_power_pca_power)

    if nargin < 5 || isempty(alignment_axis_assignment_mode)
        alignment_axis_assignment_mode = "variance_order";
    end
    if nargin < 6
        flow_ux = [];
    end
    if nargin < 7
        flow_uy = [];
    end
    if nargin < 8
        eta_power_reference_indicator = [];
    end
    if nargin < 9 || isempty(alignment_eta_power_pca_power)
        alignment_eta_power_pca_power = 2;
    end
    alignment_axis_assignment_mode = sanitizeAlignmentAxisAssignmentMode(alignment_axis_assignment_mode);
    alignment_eta_power_pca_power = sanitizePositiveScalar( ...
        alignment_eta_power_pca_power, "alignment_eta_power_pca_power");

    info = emptyAlignmentMetadata();
    indicator(~isfinite(indicator) | indicator < 0) = 0;
    if sum(indicator(:)) <= 0
        is_valid = false;
        return;
    end

    [centroid, pca_axis_1, pca_axis_2, pca_lambda_1, pca_lambda_2] = ...
        computeWeightedPca(Xq, Yq, indicator);
    [flow_normal_ref, has_flow_reference, flow_reference_source] = ...
        referenceFlowNormalAxisFromFields(flow_ux, flow_uy, indicator, indicator, Xq, Yq, centroid);
    eta_power_tangent_ref = [NaN, NaN];
    has_eta_power_reference = false;
    if alignment_axis_assignment_mode == "eta_power"
        [eta_power_tangent_ref, has_eta_power_reference] = referenceEtaPowerTangentAxis( ...
            eta_power_reference_indicator, Xq, Yq, sector_def, centroid, ...
            alignment_eta_power_pca_power);
    end
    [e_major, e_minor, lambda_major, lambda_minor, axis_assignment_mode, ...
        axis_reference, axis_swap_detected] = assignAlignmentAxes( ...
        pca_axis_1, pca_axis_2, pca_lambda_1, pca_lambda_2, ...
        sector_def, centroid, alignment_axis_assignment_mode, ...
        flow_normal_ref, has_flow_reference, flow_reference_source, ...
        eta_power_tangent_ref, has_eta_power_reference);
    sigma_major = sqrt(lambda_major);
    info.centroid = centroid;
    info.anchor = centroid;
    info.major_axis = e_major;
    info.minor_axis = e_minor;
    info.lambda_major = lambda_major;
    info.lambda_minor = lambda_minor;
    info.sigma_major = sigma_major;
    info.sigma_minor = sqrt(lambda_minor);
    info.tangent_axis = e_major;
    info.normal_axis = e_minor;
    info.lambda_tangent = lambda_major;
    info.lambda_normal = lambda_minor;
    info.sigma_tangent = sigma_major;
    info.sigma_normal = info.sigma_minor;
    info.axis_assignment_mode = axis_assignment_mode;
    info.axis_reference = axis_reference;
    info.axis_swap_detected = axis_swap_detected;
    info.axis_degenerate = false;
    info.flow_reference_axis = flow_normal_ref;
    info.flow_reference_source = flow_reference_source;
    if isfinite(pca_lambda_2) && pca_lambda_2 > 0
        info.pca_eigenvalue_ratio = pca_lambda_1 / pca_lambda_2;
    else
        info.pca_eigenvalue_ratio = Inf;
    end
    info.display_name = sector_def.display_name;
    is_valid = all(isfinite([centroid, e_major, e_minor])) && ...
        isfinite(sigma_major) && sigma_major > 0;
end
