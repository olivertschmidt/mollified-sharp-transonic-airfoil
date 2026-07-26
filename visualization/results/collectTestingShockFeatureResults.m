function feature_table = collectTestingShockFeatureResults(model)
    fprintf("Extracting postprocessed shock features for %d testing samples.\n", ...
        numel(model.testing_alpha));

    rows = cell(numel(model.testing_alpha), 1);
    for sample_idx = 1:numel(model.testing_alpha)
        reference = indexedReferenceSample(model, "testing", sample_idx);
        reference_p = referencePressureField(model, reference);
        [~, ~, predicted_p] = predictSharpenedPressureFields( ...
            model, reference.alpha, reference.mach);

        ref_features = shockFeaturesFromPressureField( ...
            model, reference_p, reference.mach);
        pred_features = shockFeaturesFromPressureField( ...
            model, predicted_p, reference.mach);

        rows{sample_idx} = combineShockFeatureRows( ...
            reference, ref_features, pred_features);
    end

    rows = rows(~cellfun(@isempty, rows));
    if isempty(rows)
        feature_table = table();
    else
        feature_table = vertcat(rows{:});
    end
end
