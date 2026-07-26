function mode = sanitizeEtaNormalization(mode)
    mode = lower(strtrim(string(mode)));
    if strlength(mode) == 0
        mode = "global_peak";
    end

    if mode == "unnormalized" || mode == "s_sigma" || mode == "smoothed_indicator"
        mode = "none";
    elseif mode == "global" || mode == "unit_peak" || mode == "global_max"
        mode = "global_peak";
    elseif mode == "wall" || mode == "wall_peak" || mode == "airfoil_peak" || ...
            mode == "centerline_peak" || mode == "axis_peak"
        mode = "wall_peak";
    elseif mode == "guarded_row" || mode == "guarded_row_max" || mode == "limited_row_peak"
        mode = "guarded_row_peak";
    elseif mode == "binary" || mode == "support_global_peak" || mode == "binary_global"
        mode = "binary_global_peak";
    elseif mode == "binary_line" || mode == "line_peak" || ...
            mode == "support_line_peak" || mode == "theoretical_line_peak"
        mode = "binary_line_peak";
    end
    mode = string(validatestring(char(mode), ...
        {'none', 'global_peak', 'wall_peak', 'guarded_row_peak', 'binary_global_peak', 'binary_line_peak', 'row_peak'}));
end
