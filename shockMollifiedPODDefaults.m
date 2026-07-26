function options = shockMollifiedPODDefaults()
%SHOCKMOLLIFIEDPODDEFAULTS Default settings for the RAE2822 demonstration.
%
% Edit values in run_RAE2822_example.m rather than modifying this function.
% The fields are grouped by the scientific operation that uses them.

options = struct();

options.paths.data_root = "";
options.paths.training_file = "RAE2822_cyc.mat";
options.paths.testing_file = "RAE2822.mat";
options.paths.cache_directory = fullfile("cache", "RAE2822");
options.paths.output_directory = fullfile( ...
    fileparts(mfilename("fullpath")), "output");

options.data.auto_download = true;
options.data.keep_download_archive = false;
options.data.python_executable = "";
options.data.validate_velocity_contract = true;
options.data.maximum_contract_samples = Inf;
options.data.maximum_median_direction_error_deg = 5;
options.data.maximum_median_speed_relative_error = 0.1;

options.physics.speed_of_sound = 340.0;
options.physics.reynolds_number = 6.5e6;
options.physics.kinematic_viscosity = 1.46e-5;

options.grid.n = 250;
options.grid.x_limits = [-0.5, 1.5];
options.grid.y_limits = [-1.0, 1.0];
options.grid.minimum_alpha = 0.0;
options.grid.minimum_mach = 0.615;
options.grid.airfoil_interior_fill = "nearest";

options.indicator.mach_gate_center = 0.99;
options.indicator.mach_gate_width = 0.5;
options.indicator.pressure_scale_floor_relative = 1e-10;
options.indicator.reference_fraction = 0.5;
options.indicator.floor = 0.125;
options.indicator.presence_point_threshold = 0.125;
options.indicator.presence_integral_threshold = 1e-4;
options.indicator.trace_mode = "binary";
options.indicator.max_shocks_per_sector = [0, 1, 1, 1, 1];

% These settings are used only for evaluation of shock features in predicted
% pressure fields. They do not enter the training shock indicator.
options.indicator.feature_point_threshold = 0.125;
options.indicator.feature_integral_threshold = 0;
options.indicator.feature_jump_half_width = [];

options.mollification.sigma = 0.075;
options.mollification.kernel = "wendland_c4";
options.mollification.integration_domain = "local_support";
options.mollification.support_tolerance = 1e-3;
options.mollification.eta_normalization = "row_peak";
options.mollification.guarded_row_peak_min_fraction = 0.25;
options.mollification.guarded_row_peak_min_width_sigma = 1.0;
options.mollification.guarded_row_peak_power = 0.75;
options.mollification.surface_bridge_by_sector = ...
    [false, true, true, false, false];

options.alignment.transform_mass = "eta";
options.alignment.axis_assignment = "variance_order";
options.alignment.axis_isotropy_ratio_tolerance = eps;
options.alignment.eta_power = 1;
options.alignment.pstar_zero_line_threshold = 0.05;
options.alignment.shock_trace_source = "raw";
options.alignment.domain_half_width_sigma = 3;
options.alignment.use_anisotropic_box = true;
options.alignment.box_multipliers = [1, 1];
options.alignment.box_scale_mode = "independent";
options.alignment.principal_axis_display_scale = 1;
options.alignment.reject_centroid_outside_sector = true;

options.pod.mollified_energy = 0.999;
options.pod.sharp_energy = 0.999;
options.pod.standard_energy = 0.999;
options.pod.mollified_max_modes = Inf;
options.pod.sharp_max_modes = Inf;
options.pod.standard_max_modes = Inf;
options.pod.use_surface_pressure_extension = false;

empty_gpr = struct( ...
    "initial_length_scale", [], ...
    "initial_sigma_fraction", [], ...
    "sigma_lower_fraction", [], ...
    "fix_hyperparameters", false);
options.gpr.alignment = empty_gpr;
options.gpr.presence = empty_gpr;
options.gpr.mollified = empty_gpr;
options.gpr.sharp = empty_gpr;
options.gpr.standard = empty_gpr;

options.run.train_standard_baseline = true;
options.run.collect_testing_shock_features = true;
options.run.compute_errors = true;
options.run.random_seed = 1;
options.run.verbose = true;
options.run.maximum_training_samples = Inf;
options.run.maximum_testing_samples = Inf;

options.output.open_model_explorer = true;
options.output.open_decomposition_explorer = true;
options.output.open_error_figure = true;
options.output.show_gpr_surfaces = false;
options.output.show_manifold_comparison = false;
options.output.show_surface_error_figure = false;
options.output.show_indicator_integral_figure = false;
options.output.show_pod_diagnostics = true;
options.output.make_figure_handles_visible = true;
end
