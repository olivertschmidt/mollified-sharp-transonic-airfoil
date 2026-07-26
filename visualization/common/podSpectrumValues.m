function [lambda_values, cumulative_energy] = podSpectrumValues(pod_model)
    lambda_values = [];
    cumulative_energy = [];
    if isempty(pod_model) || ~isstruct(pod_model)
        return;
    end
    if isfield(pod_model, "lambda") && ~isempty(pod_model.lambda)
        lambda_values = double(pod_model.lambda(:));
    elseif isfield(pod_model, "energy") && ~isempty(pod_model.energy)
        cumulative = double(pod_model.energy(:));
        lambda_values = diff([0; cumulative]);
    else
        return;
    end

    lambda_values(~isfinite(lambda_values) | lambda_values < 0) = 0;
    if ~any(lambda_values > 0)
        lambda_values = [];
        return;
    end
    cumulative_energy = cumsum(lambda_values) / max(sum(lambda_values), eps);
end
