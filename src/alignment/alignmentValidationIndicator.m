function indicator = alignmentValidationIndicator( ...
        s_indicator, eta_l, p_star_l, alignment_transform_pca_mode)
    alignment_transform_pca_mode = sanitizeAlignmentTransformPcaMode(alignment_transform_pca_mode);
    if alignment_transform_pca_mode == "s"
        indicator = s_indicator;
    elseif alignment_transform_pca_mode == "pstar_zero_line"
        indicator = abs(p_star_l);
    else
        indicator = eta_l;
    end
    indicator(~isfinite(indicator) | indicator < 0) = 0;
end
