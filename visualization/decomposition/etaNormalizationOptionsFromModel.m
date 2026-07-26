function options = etaNormalizationOptionsFromModel(model)
    options = struct();
    if nargin >= 1 && isfield(model, "eta_normalization_options") && ...
            isstruct(model.eta_normalization_options)
        options = model.eta_normalization_options;
    end
end
