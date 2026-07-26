function pressure = predictStandardPODPressure(model, alpha, mach)
%PREDICTSTANDARDPODPRESSURE Evaluate the undecomposed POD--GPR baseline.

if ~isfield(model, "standard_pod_model") || isempty(model.standard_pod_model)
    error("The model does not contain a trained standard POD baseline.");
end

pressure_vector = predictPodGprModelBase( ...
    model.standard_pod_model, alpha, mach);
pressure = reshape(pressure_vector, size(model.Xq));
pressure(~isfinite(pressure)) = 0;
end
