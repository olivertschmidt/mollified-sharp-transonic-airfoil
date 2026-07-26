function use_box = resolveAlignmentAnisotropicBox(value, alignment_transform_pca_mode)
    if nargin < 2 || isempty(alignment_transform_pca_mode)
        alignment_transform_pca_mode = "eta";
    end
    default_box = sanitizeAlignmentTransformPcaMode(alignment_transform_pca_mode) == "pstar_zero_line";
    if nargin < 1 || isempty(value)
        use_box = default_box;
        return;
    end
    if ischar(value) || isstring(value)
        value = lower(strtrim(string(value)));
        if strlength(value) == 0 || value == "auto" || value == "default"
            use_box = default_box;
        elseif value == "true" || value == "on" || value == "yes" || value == "anisotropic"
            use_box = true;
        elseif value == "false" || value == "off" || value == "no" || value == "square" || value == "isotropic"
            use_box = false;
        else
            error("alignment_anisotropic_box must be true, false, [], or 'auto'.");
        end
        return;
    end
    if ~(isscalar(value) && (islogical(value) || isnumeric(value)) && isfinite(double(value)))
        error("alignment_anisotropic_box must be true, false, [], or 'auto'.");
    end
    use_box = logical(value);
end
