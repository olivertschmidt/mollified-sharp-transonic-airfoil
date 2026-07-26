function physical_p_star = predictPhysicalPStarField(sector_model, alpha, mach, model, transform)
    physical_p_star = zeros(size(model.Xq));
    if ~sector_model.active || isempty(sector_model.p_star_pod_model) || isempty(sector_model.transform_model)
        return;
    end

    if nargin < 5 || isempty(transform)
        [has_shock, ~] = predictShockPresence(sector_model.presence_model, alpha, mach);
        if ~has_shock
            return;
        end
        transform = predictAlignmentTransform(sector_model.transform_model, alpha, mach);
    elseif isfield(transform, "has_shock") && ~transform.has_shock
        return;
    end
    if rejectPredictedShockCentroidOutsideSectorFromModel(model) && ...
            ~predictedShockCentroidInSector(sector_model, transform, model.Xq, model.Yq)
        return;
    end

    aligned_p_star_vec = predictPodGprModel(sector_model.p_star_pod_model, alpha, mach);
    aligned_p_star = reshape(aligned_p_star_vec, sector_model.p_star_pod_model.field_size);
    physical_p_star = mapAlignedSignedFieldToPhysicalGrid( ...
        aligned_p_star, sector_model, transform, model.Xq, model.Yq);
end
