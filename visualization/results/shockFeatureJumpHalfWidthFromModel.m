function jump_half_width = shockFeatureJumpHalfWidthFromModel(model)
    if isfield(model, "shock_feature_jump_half_width") && ...
            isscalar(model.shock_feature_jump_half_width) && ...
            isfinite(model.shock_feature_jump_half_width) && ...
            model.shock_feature_jump_half_width > 0
        jump_half_width = double(model.shock_feature_jump_half_width);
        return;
    end
    sigma_value = 0;
    if isfield(model, "sigma") && isfinite(model.sigma) && model.sigma > 0
        sigma_value = model.sigma;
    end
    jump_half_width = max(2 * gridSpacingFromModel(model, "x"), 0.5 * sigma_value);
end
