function tol = etaSupportToleranceFromModel(model)
    tol = 1e-12;
    if nargin >= 1 && isfield(model, "eta_support_tol")
        tol = double(model.eta_support_tol);
    end
    if ~(isscalar(tol) && isfinite(tol) && tol >= 0)
        tol = 1e-12;
    end
end
