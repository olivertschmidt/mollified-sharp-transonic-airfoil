function [eta_power_tangent_ref, has_reference] = referenceEtaPowerTangentAxis( ...
        eta_l, Xq, Yq, sector_def, fallback_centroid, alignment_eta_power_pca_power)
    if nargin < 6 || isempty(alignment_eta_power_pca_power)
        alignment_eta_power_pca_power = 2;
    end
    eta_power_weights = etaPowerPcaWeights(eta_l, alignment_eta_power_pca_power);
    [eta_power_tangent_ref, has_reference] = referenceTangentAxisFromIndicator( ...
        eta_power_weights, Xq, Yq, sector_def, fallback_centroid);
end
