function L = sanitizeAlignmentAnisotropicBoxL(L)
    L = double(L(:)');
    if isscalar(L)
        L = repmat(L, 1, 2);
    end
    if numel(L) ~= 2 || any(~isfinite(L) | L <= 0)
        error("alignment_anisotropic_box_L must be a positive scalar or two-entry vector [perp, parallel].");
    end
end
