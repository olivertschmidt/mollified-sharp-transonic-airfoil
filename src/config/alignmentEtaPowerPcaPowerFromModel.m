function power_value = alignmentEtaPowerPcaPowerFromModel(model)
    power_value = 2;
    if isstruct(model) && isfield(model, "alignment_eta_power_pca_power")
        power_value = model.alignment_eta_power_pca_power;
    end
    power_value = sanitizePositiveScalar(power_value, "alignment_eta_power_pca_power");
end
