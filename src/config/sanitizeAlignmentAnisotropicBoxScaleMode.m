function mode = sanitizeAlignmentAnisotropicBoxScaleMode(mode)
    mode = lower(strtrim(string(mode)));
    if strlength(mode) == 0
        mode = "independent";
    end
    if mode == "separate" || mode == "separate_axes" || mode == "axis"
        mode = "independent";
    elseif mode == "major" || mode == "major_axis" || mode == "principal" || ...
            mode == "principal_axis" || mode == "tangent" || mode == "tangent_axis"
        mode = "major_axis";
    end
    mode = string(validatestring(char(mode), {'independent', 'major_axis'}));
end
