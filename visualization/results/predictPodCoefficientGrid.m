function values = predictPodCoefficientGrid(pod_model, coeff_idx, query_params)
    if isempty(pod_model.gpr_models{coeff_idx})
        values = repmat(pod_model.constant_coefficients(coeff_idx), size(query_params, 1), 1);
    else
        values = predict(pod_model.gpr_models{coeff_idx}, query_params);
    end
end
