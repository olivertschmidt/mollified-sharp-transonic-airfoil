function mode = sanitizeAlignmentTransformPcaMode(mode)
    mode = lower(strtrim(string(mode)));
    if strlength(mode) == 0
        mode = "eta";
    end
    if mode == "s_weighted" || mode == "s_pca" || mode == "shock_indicator"
        mode = "s";
    elseif mode == "eta_weighted" || mode == "eta_pca" || mode == "current" || mode == "default"
        mode = "eta";
    elseif mode == "eta_power_pca" || mode == "eta_power" || ...
            mode == "powered_eta" || mode == "powered_eta_pca"
        mode = "eta_power";
    elseif mode == "pstar_zero_line" || mode == "p_star_zero_line" || ...
            mode == "pstar_zero" || mode == "p_star_zero" || ...
            mode == "sharp_zero_line" || mode == "zero_line"
        mode = "pstar_zero_line";
    elseif mode == "s_pose_eta_scale" || mode == "hybrid"
        mode = "mixed";
    end
    mode = string(validatestring(char(mode), {'s', 'eta', 'eta_power', 'pstar_zero_line', 'mixed'}));
end
