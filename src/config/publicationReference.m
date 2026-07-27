function reference = publicationReference()
%PUBLICATIONREFERENCE Reference values reported for the RAE2822 application.

reference = struct();
reference.training_sample_count = 332;
reference.testing_sample_count = 327;
reference.mean_training_pressure_l2_relative = 0.0288142;
reference.mean_training_surface_cp_mae = 0.0152406;
reference.mean_testing_pressure_l2_relative = 0.0526190;
reference.mean_testing_surface_cp_mae = 0.0234297;
reference.mollified_pod_rank = 28;
reference.total_sharp_pod_rank = 271;
reference.total_regression_count = 327;
reference.standard_pod_rank = 59;
reference.mean_standard_training_pressure_l2_relative = ...
    0.0390177666678807;
reference.mean_standard_training_surface_cp_mae = ...
    0.0214803940069296;
reference.mean_standard_testing_pressure_l2_relative = ...
    0.0765271102481669;
reference.mean_standard_testing_surface_cp_mae = ...
    0.0350549319883707;
reference.sector_presence_counts = [284, 128, 33, 23];
reference.shock_free_training_count = 48;
reference.metric_absolute_tolerance = 5e-6;
end
