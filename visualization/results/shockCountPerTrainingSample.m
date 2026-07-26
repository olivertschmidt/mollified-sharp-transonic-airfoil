function shock_count = shockCountPerTrainingSample(model)
    if isfield(model, "has_shock_sector") && ...
            size(model.has_shock_sector, 1) == numel(model.training_alpha)
        shock_count = sum(logical(model.has_shock_sector), 2);
    else
        shock_count = zeros(numel(model.training_alpha), 1);
    end
    shock_count = max(0, round(double(shock_count(:))));
end
