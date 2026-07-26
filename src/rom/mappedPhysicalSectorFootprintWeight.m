function [physical_weight, transform] = mappedPhysicalSectorFootprintWeight(sector_model, alpha, mach, model)
    [has_shock, shock_score] = predictShockPresence(sector_model.presence_model, alpha, mach);
    if ~has_shock || ~sector_model.active
        physical_weight = zeros(size(model.Xq));
        transform = emptyPredictedTransform(sector_model, shock_score);
        return;
    end

    aligned_weight = sectorEqualAlignedFootprintWeight(sector_model);
    transform = predictAlignmentTransform(sector_model.transform_model, alpha, mach);
    if rejectPredictedShockCentroidOutsideSectorFromModel(model) && ...
            ~predictedShockCentroidInSector(sector_model, transform, model.Xq, model.Yq)
        physical_weight = zeros(size(model.Xq));
        transform = emptyPredictedTransform(sector_model, shock_score);
        return;
    end
    transform.has_shock = true;
    transform.shock_score = shock_score;
    physical_weight = mapAlignedFootprintToPhysicalGrid( ...
        aligned_weight, sector_model, transform, model.Xq, model.Yq);
    physical_weight(~isfinite(physical_weight) | physical_weight < 0) = 0;
    physical_weight = double(physical_weight > 0);
end
