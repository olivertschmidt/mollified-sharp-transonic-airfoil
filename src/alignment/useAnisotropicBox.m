function use_anisotropic = useAnisotropicBox(info, alignment_anisotropic_box, scale_mode)
    use_anisotropic = false;
    if nargin < 2 || ~alignment_anisotropic_box || ~isstruct(info) || ...
            ~isfield(info, "sigma_major") || ~(isfinite(info.sigma_major) && info.sigma_major > 0)
        return;
    end
    if nargin < 3 || isempty(scale_mode)
        scale_mode = "independent";
    end
    scale_mode = sanitizeAlignmentAnisotropicBoxScaleMode(scale_mode);
    if ~isfield(info, "lambda_major") || ...
            ~(isfinite(info.lambda_major) && info.lambda_major > 0)
        return;
    end
    if scale_mode == "independent" && ...
            (~isfield(info, "lambda_minor") || ...
             ~(isfinite(info.lambda_minor) && info.lambda_minor > 0))
        return;
    end
    use_anisotropic = true;
end
