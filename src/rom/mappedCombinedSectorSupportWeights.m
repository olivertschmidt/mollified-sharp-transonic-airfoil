function [combined_weight, transforms, sector_weight_fields] = mappedCombinedSectorSupportWeights(model, alpha, mach)
    % Superpose mapped sector footprints for visualization. The actual
    % p_star prediction adds packet fields directly.
    n_sectors = numel(model.sector_models);
    sector_weight_fields = zeros([size(model.Xq), n_sectors]);
    transforms = repmat(emptyPredictedTransform(model.sector_models{1}, NaN), 1, n_sectors);
    for sector_idx = 1:n_sectors
        [sector_weight, sector_transform] = mappedPhysicalSectorFootprintWeight( ...
            model.sector_models{sector_idx}, alpha, mach, model);
        sector_weight_fields(:, :, sector_idx) = sector_weight;
        transforms(sector_idx) = sector_transform;
    end
    sector_weight_fields(~isfinite(sector_weight_fields) | sector_weight_fields < 0) = 0;
    combined_weight = sum(sector_weight_fields, 3);
    combined_weight(~isfinite(combined_weight) | combined_weight < 0) = 0;
end
