function [s_tangent_ref, has_reference] = referenceTangentAxisFromIndicator( ...
        s_indicator, Xq, Yq, sector_def, fallback_centroid)
    s_tangent_ref = [NaN, NaN];
    has_reference = false;
    s_indicator = double(s_indicator);
    s_indicator(~isfinite(s_indicator) | s_indicator < 0) = 0;
    if sum(s_indicator(:)) <= 0
        return;
    end
    [s_centroid, s_axis_1, ~, s_lambda_1, ~] = computeWeightedPca(Xq, Yq, s_indicator);
    if ~(isfinite(s_lambda_1) && s_lambda_1 > 0) || ~all(isfinite(s_centroid))
        s_centroid = fallback_centroid;
    end
    s_tangent_ref = orientAssignedTangentAxis(s_axis_1, sector_def, s_centroid);
    has_reference = all(isfinite(s_tangent_ref));
end
