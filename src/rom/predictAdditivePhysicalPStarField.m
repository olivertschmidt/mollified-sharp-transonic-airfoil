function combined_p_star = predictAdditivePhysicalPStarField( ...
    model, alpha, mach, transforms)
    combined_p_star = zeros(size(model.Xq));
    for sector_idx = 1:numel(model.sector_models)
        if nargin >= 4 && ~isempty(transforms) && numel(transforms) >= sector_idx
            transform = transforms(sector_idx);
        else
            transform = [];
        end
        sector_p_star = predictPhysicalPStarField( ...
            model.sector_models{sector_idx}, alpha, mach, model, transform);
        sector_p_star(~isfinite(sector_p_star)) = 0;
        combined_p_star = combined_p_star + sector_p_star;
    end
    combined_p_star(~isfinite(combined_p_star)) = 0;
end
