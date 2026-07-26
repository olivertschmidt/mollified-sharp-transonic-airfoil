function weights = etaPowerPcaWeights(eta_l, alignment_eta_power_pca_power)
    alignment_eta_power_pca_power = sanitizePositiveScalar( ...
        alignment_eta_power_pca_power, "alignment_eta_power_pca_power");
    weights = double(eta_l);
    weights(~isfinite(weights) | weights < 0) = 0;
    weights = weights .^ alignment_eta_power_pca_power;
    weights(~isfinite(weights) | weights < 0) = 0;
end
