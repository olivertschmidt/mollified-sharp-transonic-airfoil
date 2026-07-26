function field_vec = predictPodGprModelBase(pod_model, alpha, mach)
    if pod_model.n_modes == 0
        field_vec = pod_model.mean;
        return;
    end

    coeff = zeros(1, pod_model.n_modes);
    query = [alpha, mach];
    for j = 1:pod_model.n_modes
        if isempty(pod_model.gpr_models{j})
            coeff(j) = pod_model.constant_coefficients(j);
        else
            coeff(j) = predict(pod_model.gpr_models{j}, query);
        end
    end

    field_vec = coeff * pod_model.basis' + pod_model.mean;
    field_vec(~isfinite(field_vec)) = 0;
end
