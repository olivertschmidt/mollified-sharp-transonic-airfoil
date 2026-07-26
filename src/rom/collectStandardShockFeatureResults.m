function feature_table = collectStandardShockFeatureResults(model)
%COLLECTSTANDARDSHOCKFEATURERESULTS Postprocess standard-POD test predictions.

n_samples = numel(model.testing_alpha);
fprintf("Extracting standard-POD shock features for %d testing samples.\n", ...
    n_samples);
rows = cell(n_samples, 1);
for sample_index = 1:n_samples
    reference = indexedReferenceSample(model, "testing", sample_index);
    reference_pressure = referencePressureField(model, reference);
    predicted_pressure = predictStandardPODPressure( ...
        model, reference.alpha, reference.mach);
    reference_features = shockFeaturesFromPressureField( ...
        model, reference_pressure, reference.mach);
    predicted_features = shockFeaturesFromPressureField( ...
        model, predicted_pressure, reference.mach);
    rows{sample_index} = combineShockFeatureRows( ...
        reference, reference_features, predicted_features);
end
feature_table = vertcat(rows{:});
end
