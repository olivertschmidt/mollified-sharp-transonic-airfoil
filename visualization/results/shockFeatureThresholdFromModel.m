function threshold = shockFeatureThresholdFromModel(model)
    if isfield(model, "shock_feature_s_threshold") && ...
            isscalar(model.shock_feature_s_threshold) && ...
            isfinite(model.shock_feature_s_threshold)
        threshold = double(model.shock_feature_s_threshold);
    elseif isfield(model, "s_floor") && isfinite(model.s_floor)
        threshold = model.s_floor;
    else
        threshold = 0.125;
    end
end
