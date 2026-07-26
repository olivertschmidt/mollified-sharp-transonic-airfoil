function threshold = shockFeatureIntegralThresholdFromModel(model)
    if isfield(model, "shock_feature_integral_threshold") && ...
            isscalar(model.shock_feature_integral_threshold) && ...
            isfinite(model.shock_feature_integral_threshold)
        threshold = double(model.shock_feature_integral_threshold);
    else
        threshold = 0;
    end
end
