function smoothing_weight = cdfRawGradientSuppressionWeight(eta_seg_components)
    if isvector(eta_seg_components)
        eta_seg_components = eta_seg_components(:);
    end
    smoothing_weight = sum(eta_seg_components, 2);
    smoothing_weight(~isfinite(smoothing_weight) | smoothing_weight < 0) = 0;
    smoothing_weight = min(smoothing_weight, 1);
end
