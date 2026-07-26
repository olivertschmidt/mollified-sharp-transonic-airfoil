function [L_perp, L_parallel] = anisotropicAlignmentBoxScales( ...
        info, shock_domain_half_width_major_sigma, L, scale_mode)
    shock_domain_half_width_major_sigma = sanitizePositiveScalar( ...
        shock_domain_half_width_major_sigma, "shock_domain_half_width_major_sigma");
    L = sanitizeAlignmentAnisotropicBoxL(L);
    if nargin < 4 || isempty(scale_mode)
        scale_mode = "independent";
    end
    scale_mode = sanitizeAlignmentAnisotropicBoxScaleMode(scale_mode);
    major_scale = sqrt(max(info.lambda_major, eps));
    if scale_mode == "major_axis"
        minor_scale = major_scale;
    else
        minor_scale = sqrt(max(info.lambda_minor, eps));
    end
    L_perp = max(shock_domain_half_width_major_sigma * L(1) * minor_scale, eps);
    L_parallel = max(shock_domain_half_width_major_sigma * L(2) * major_scale, eps);
end
