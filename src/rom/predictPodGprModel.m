function field_vec = predictPodGprModel(pod_model, alpha, mach)
    field_vec = predictPodGprModelBase(pod_model, alpha, mach);
    field_vec(~isfinite(field_vec)) = 0;
end
