function label = alignmentTransformPcaModeLabel(mode)
    mode = sanitizeAlignmentTransformPcaMode(mode);
    switch mode
        case "s"
            label = "thresholded s_l for pose and scale";
        case "eta"
            label = "partitioned eta_l for pose/scale with physical tangent-normal axis assignment";
        case "eta_power"
            label = "powered eta_l PCA for pose with eta_l-projected scale";
        case "pstar_zero_line"
            label = "p_star_l zero-line pose with |p_star_l| anisotropic scale";
        otherwise
            label = "thresholded s_l for pose, partitioned eta_l for scale";
    end
end
