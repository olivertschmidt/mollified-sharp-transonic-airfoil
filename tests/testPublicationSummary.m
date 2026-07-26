function testPublicationSummary()
%TESTPUBLICATIONSUMMARY Check publication metric and rank accounting.

reference = publicationReference();
model = struct();
model.training_sample_id = (1:reference.training_sample_count)';
model.testing_sample_id = (1:reference.testing_sample_count)';
model.p_tilde_pod_model = struct("n_modes", ...
    reference.mollified_pod_rank);
model.standard_pod_model = struct("n_modes", 59);
model.has_shock_sector = false(reference.training_sample_count, 4);
for i = 1:4
    model.has_shock_sector(1:reference.sector_presence_counts(i), i) = true;
end
sharp_ranks = [100, 80, 50, 41];
model.sector_models = cell(1, 4);
for i = 1:4
    model.sector_models{i} = struct( ...
        "sample_id", (1:10)', ...
        "p_star_pod_model", struct("n_modes", sharp_ranks(i)), ...
        "transform_model", struct("gpr_models", {cell(1, 6)}), ...
        "presence_model", struct("gpr_model", 1));
end

training = repmat(emptyPredictionErrorResult("training"), ...
    reference.training_sample_count, 1);
testing = repmat(emptyPredictionErrorResult("testing"), ...
    reference.testing_sample_count, 1);
for i = 1:numel(training)
    training(i).pressure_l2_relative = ...
        reference.mean_training_pressure_l2_relative;
    training(i).cp_mae = reference.mean_training_surface_cp_mae;
end
for i = 1:numel(testing)
    testing(i).pressure_l2_relative = ...
        reference.mean_testing_pressure_l2_relative;
    testing(i).cp_mae = reference.mean_testing_surface_cp_mae;
end
results.mollified_sharp.training = training;
results.mollified_sharp.testing = testing;
standard_training = training;
standard_testing = testing;
for i = 1:numel(standard_training)
    standard_training(i).pressure_l2_relative = ...
        reference.mean_standard_training_pressure_l2_relative;
    standard_training(i).cp_mae = ...
        reference.mean_standard_training_surface_cp_mae;
end
for i = 1:numel(standard_testing)
    standard_testing(i).pressure_l2_relative = ...
        reference.mean_standard_testing_pressure_l2_relative;
    standard_testing(i).cp_mae = ...
        reference.mean_standard_testing_surface_cp_mae;
end
results.standard.training = standard_training;
results.standard.testing = standard_testing;

summary = summarizePublicationResults(model, results, false);
assert(summary.reference_match);
assert(summary.total_sharp_pod_rank == 271);
assert(summary.total_regression_count == 327);
assert(summary.shock_free_training_count == 48);
assert(isequal(summary.shock_presence_counts, [284, 128, 33, 23]));
assert(summary.standard_reference_metrics_match);

options = publicationOptions();
assert(options.grid.n == 250);
assert(isinf(options.run.maximum_training_samples));
assert(isinf(options.run.maximum_testing_samples));
assert(options.publication.version == uint32(1));
assert(options.pod.standard_max_modes == 59);
end
