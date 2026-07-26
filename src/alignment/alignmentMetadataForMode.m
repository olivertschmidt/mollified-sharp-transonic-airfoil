function [info, is_valid] = alignmentMetadataForMode( ...
        s_indicator, eta_l, Xq, Yq, sector_def, alignment_transform_pca_mode, ...
        alignment_axis_assignment_mode, alignment_axis_isotropy_ratio_tol, ...
        alignment_eta_power_pca_power, flow_ux, flow_uy, p_field, ...
        p_star_l, region_mask, pstar_zero_line_threshold)
    if nargin < 7 || isempty(alignment_axis_assignment_mode)
        alignment_axis_assignment_mode = "flow_normal";
    end
    if nargin < 8 || isempty(alignment_axis_isotropy_ratio_tol)
        alignment_axis_isotropy_ratio_tol = 1.15;
    end
    if nargin < 9 || isempty(alignment_eta_power_pca_power)
        alignment_eta_power_pca_power = 2;
    end
    if nargin < 10
        flow_ux = [];
    end
    if nargin < 11
        flow_uy = [];
    end
    if nargin < 12
        p_field = [];
    end
    if nargin < 13
        p_star_l = [];
    end
    if nargin < 14 || isempty(region_mask)
        region_mask = true(size(Xq));
    end
    if nargin < 15 || isempty(pstar_zero_line_threshold)
        pstar_zero_line_threshold = 0.05;
    end
    alignment_transform_pca_mode = sanitizeAlignmentTransformPcaMode(alignment_transform_pca_mode);
    alignment_axis_assignment_mode = sanitizeAlignmentAxisAssignmentMode(alignment_axis_assignment_mode);
    alignment_axis_isotropy_ratio_tol = sanitizePositiveScalar( ...
        alignment_axis_isotropy_ratio_tol, "alignment_axis_isotropy_ratio_tol");
    alignment_eta_power_pca_power = sanitizePositiveScalar( ...
        alignment_eta_power_pca_power, "alignment_eta_power_pca_power");
    pstar_zero_line_threshold = sanitizePositiveScalar( ...
        pstar_zero_line_threshold, "pstar_zero_line_threshold");
    switch alignment_transform_pca_mode
        case "s"
            [info, is_valid] = computeAlignmentMetadataForIndicator( ...
                s_indicator, Xq, Yq, sector_def, alignment_axis_assignment_mode, ...
                flow_ux, flow_uy, eta_l, alignment_eta_power_pca_power);
        case "pstar_zero_line"
            % This transform mode defines its own tangent, normal, and scale
            % from p_star_l, so alignment_axis_assignment_mode is bypassed.
            [info, is_valid] = computePStarZeroLineAlignmentMetadata( ...
                p_star_l, Xq, Yq, sector_def, region_mask, pstar_zero_line_threshold);
        case "eta"
            [info, is_valid] = computeEtaAlignmentMetadataWithPhysicalAxes( ...
                s_indicator, eta_l, Xq, Yq, sector_def, ...
                alignment_axis_assignment_mode, alignment_axis_isotropy_ratio_tol, ...
                flow_ux, flow_uy, alignment_eta_power_pca_power, "eta", p_field);
        case "eta_power"
            [info, is_valid] = computeEtaAlignmentMetadataWithPhysicalAxes( ...
                s_indicator, eta_l, Xq, Yq, sector_def, ...
                alignment_axis_assignment_mode, alignment_axis_isotropy_ratio_tol, ...
                flow_ux, flow_uy, alignment_eta_power_pca_power, "eta_power", p_field);
        otherwise
            [info, is_valid] = computeAlignmentMetadataForIndicator( ...
                s_indicator, Xq, Yq, sector_def, alignment_axis_assignment_mode, ...
                flow_ux, flow_uy, eta_l, alignment_eta_power_pca_power);
            if is_valid
                [info, is_valid] = setAlignmentScaleFromEtaL( ...
                    info, eta_l, Xq, Yq);
            end
    end
end
