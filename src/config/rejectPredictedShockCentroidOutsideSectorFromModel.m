function reject = rejectPredictedShockCentroidOutsideSectorFromModel(model)
    reject = true;
    if isstruct(model) && isfield(model, "reject_shock_centroid_outside_sector")
        reject = model.reject_shock_centroid_outside_sector;
    end
    reject = sanitizeLogicalScalar( ...
        reject, "reject_shock_centroid_outside_sector");
end
