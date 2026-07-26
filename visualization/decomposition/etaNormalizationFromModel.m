function mode = etaNormalizationFromModel(model)
    mode = "global_peak";
    if nargin >= 1 && isfield(model, "eta_normalization")
        mode = model.eta_normalization;
    end
    mode = sanitizeEtaNormalization(mode);
end
