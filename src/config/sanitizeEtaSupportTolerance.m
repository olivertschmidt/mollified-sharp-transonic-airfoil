function tol = sanitizeEtaSupportTolerance(tol)
    tol = double(tol);
    if ~(isscalar(tol) && isfinite(tol) && tol >= 0)
        error("eta_support_tol must be a finite nonnegative scalar.");
    end
end
