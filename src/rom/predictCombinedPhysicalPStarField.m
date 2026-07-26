function combined_p_star = predictCombinedPhysicalPStarField( ...
    model, alpha, mach, transforms)
    if nargin < 4 || isempty(transforms)
        [~, transforms] = mappedCombinedSectorSupportWeights(model, alpha, mach);
    end
    combined_p_star = predictAdditivePhysicalPStarField( ...
        model, alpha, mach, transforms);
end
