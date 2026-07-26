function [p_tilde, p_star, p_sharpened] = predictSharpenedPressureFields( ...
    model, alpha, mach, transforms)
    if nargin < 4 || isempty(transforms)
        [~, transforms] = mappedCombinedSectorSupportWeights(model, alpha, mach);
    end

    p_tilde = reshape( ...
        predictPodGprModel(model.p_tilde_pod_model, alpha, mach), size(model.Xq));
    p_star = predictCombinedPhysicalPStarField(model, alpha, mach, transforms);
    p_sharpened = p_tilde + p_star;

    interior_mode = airfoilInteriorFieldModeFromModel(model);
    p_tilde = applyAirfoilInteriorFieldMode(p_tilde, model.inside_airfoil, interior_mode);
    p_star = applyAirfoilInteriorFieldMode(p_star, model.inside_airfoil, interior_mode);
    p_sharpened = applyAirfoilInteriorFieldMode(p_sharpened, model.inside_airfoil, interior_mode);
end
