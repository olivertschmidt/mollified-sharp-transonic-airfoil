function options = publicationOptions()
%PUBLICATIONOPTIONS Pinned configuration for the reported results.
%
% Keep this configuration explicit so the publication results remain
% independent of changes to the general demonstration defaults.

options = shockMollifiedPODDefaults();
options.publication.name = "RAE2822 publication configuration";
options.publication.version = uint32(1);
options.publication.reference = publicationReference();

options.grid.n = 250;
options.grid.x_limits = [-0.5, 1.5];
options.grid.y_limits = [-1, 1];
options.grid.minimum_alpha = 0;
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

options.mollification.sigma = 0.075;
options.mollification.kernel = "wendland_c4";
options.mollification.integration_domain = "local_support";
options.mollification.support_tolerance = 1e-3;
options.mollification.eta_normalization = "row_peak";
options.mollification.surface_bridge_by_sector = ...
    [false, true, true, false, false];

options.alignment.transform_mass = "eta";
options.alignment.axis_assignment = "variance_order";
options.alignment.axis_isotropy_ratio_tolerance = eps;
options.alignment.eta_power = 1;
options.alignment.shock_trace_source = "raw";
options.alignment.domain_half_width_sigma = 3;
options.alignment.use_anisotropic_box = true;
options.alignment.box_multipliers = [1, 1];
options.alignment.box_scale_mode = "independent";
options.alignment.reject_centroid_outside_sector = true;

options.pod.mollified_energy = 0.999;
options.pod.sharp_energy = 0.999;
options.pod.standard_energy = 0.999;
options.pod.mollified_max_modes = Inf;
options.pod.sharp_max_modes = Inf;
% The publication comparison uses a 59-mode standard-POD baseline. This cap
% does not affect the mollified--sharp model.
options.pod.standard_max_modes = 59;
options.pod.use_surface_pressure_extension = false;

options.run.maximum_training_samples = Inf;
options.run.maximum_testing_samples = Inf;
options.run.random_seed = 1;
options.run.train_standard_baseline = true;
options.run.collect_testing_shock_features = true;
options.run.compute_errors = true;
end
