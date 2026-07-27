function [model, results, artifacts] = trainRAE2822Model(options)
%TRAINRAE2822MODEL Build the physical-indicator shock-mollified POD--GPR model.
%
% The directional shock indicator is u dot grad(p), implemented in
% computeShockIndicatorScore.m.

project_directory = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(project_directory, "src")), "-begin");
addpath(genpath(fullfile(project_directory, "visualization")), "-begin");

if nargin < 1 || isempty(options)
    options = shockMollifiedPODDefaults();
end
rng(options.run.random_seed, "twister");

[root_dir, data_preparation] = ensureRAE2822Data(options);
options.paths.data_root = root_dir;
mat_cc = fullfile(root_dir, options.paths.training_file);
mat_random = fullfile(root_dir, options.paths.testing_file);
a_sound = options.physics.speed_of_sound;
Re = options.physics.reynolds_number;
nu = options.physics.kinematic_viscosity;

xgrid = [options.grid.x_limits, options.grid.n];
ygrid = [options.grid.y_limits, options.grid.n];
alpha_min = options.grid.minimum_alpha;
mach_min = options.grid.minimum_mach;
airfoil_interior_field_mode = options.grid.airfoil_interior_fill;

sigma = options.mollification.sigma;
g_sigma_kernel = options.mollification.kernel;
cdf_integration_domain = options.mollification.integration_domain;
eta_support_tol = options.mollification.support_tolerance;
eta_normalization = options.mollification.eta_normalization;
eta_guarded_row_peak_min_peak_fraction = ...
    options.mollification.guarded_row_peak_min_fraction;
eta_guarded_row_peak_min_width_sigma = ...
    options.mollification.guarded_row_peak_min_width_sigma;
eta_guarded_row_peak_transition_power = ...
    options.mollification.guarded_row_peak_power;
eta_surface_bridge_by_sector = ...
    options.mollification.surface_bridge_by_sector;

mach_gate_center = options.indicator.mach_gate_center;
mach_gate_width = options.indicator.mach_gate_width;
p_scale_floor_rel = options.indicator.pressure_scale_floor_relative;
shock_ref_fraction = options.indicator.reference_fraction;
s_floor = options.indicator.floor;
has_shock_s_threshold = options.indicator.presence_point_threshold;
has_shock_s_integral_threshold = ...
    options.indicator.presence_integral_threshold;
s_binary_trace_by_row = options.indicator.trace_mode;
max_shocks_per_sector = options.indicator.max_shocks_per_sector;
shock_feature_s_threshold = options.indicator.feature_point_threshold;
shock_feature_integral_threshold = ...
    options.indicator.feature_integral_threshold;
shock_feature_jump_half_width = options.indicator.feature_jump_half_width;

shock_domain_half_width_major_sigma = ...
    options.alignment.domain_half_width_sigma;
alignment_transform_pca_mode = options.alignment.transform_mass;
alignment_axis_assignment_mode = options.alignment.axis_assignment;
alignment_axis_isotropy_ratio_tol = ...
    options.alignment.axis_isotropy_ratio_tolerance;
alignment_eta_power_pca_power = options.alignment.eta_power;
pstar_zero_line_threshold = options.alignment.pstar_zero_line_threshold;
alignment_shock_trace_source = options.alignment.shock_trace_source;
alignment_anisotropic_box = options.alignment.use_anisotropic_box;
alignment_anisotropic_box_L = options.alignment.box_multipliers;
alignment_anisotropic_box_scale_mode = options.alignment.box_scale_mode;
principal_axis_std_scale = options.alignment.principal_axis_display_scale;
reject_shock_centroid_outside_sector = ...
    options.alignment.reject_centroid_outside_sector;

p_tilde_pod_n_modes_max = options.pod.mollified_max_modes;
p_star_pod_n_modes_max = options.pod.sharp_max_modes;
p_tilde_pod_energy_tol = options.pod.mollified_energy;
p_star_pod_energy_tol = options.pod.sharp_energy;
use_surface_pressure_extended_pod = ...
    options.pod.use_surface_pressure_extension;

alignment_transform_gpr_initial_length_scale = ...
    options.gpr.alignment.initial_length_scale;
alignment_transform_gpr_initial_sigma_fraction = ...
    options.gpr.alignment.initial_sigma_fraction;
alignment_transform_gpr_sigma_lower_fraction = ...
    options.gpr.alignment.sigma_lower_fraction;
alignment_transform_gpr_fix_hyperparameters = ...
    options.gpr.alignment.fix_hyperparameters;
shock_presence_gpr_initial_length_scale = ...
    options.gpr.presence.initial_length_scale;
shock_presence_gpr_initial_sigma_fraction = ...
    options.gpr.presence.initial_sigma_fraction;
shock_presence_gpr_sigma_lower_fraction = ...
    options.gpr.presence.sigma_lower_fraction;
shock_presence_gpr_fix_hyperparameters = ...
    options.gpr.presence.fix_hyperparameters;
p_tilde_pod_gpr_initial_length_scale = ...
    options.gpr.mollified.initial_length_scale;
p_tilde_pod_gpr_initial_sigma_fraction = ...
    options.gpr.mollified.initial_sigma_fraction;
p_tilde_pod_gpr_sigma_lower_fraction = ...
    options.gpr.mollified.sigma_lower_fraction;
p_tilde_pod_gpr_fix_hyperparameters = ...
    options.gpr.mollified.fix_hyperparameters;
p_star_pod_gpr_initial_length_scale = ...
    options.gpr.sharp.initial_length_scale;
p_star_pod_gpr_initial_sigma_fraction = ...
    options.gpr.sharp.initial_sigma_fraction;
p_star_pod_gpr_sigma_lower_fraction = ...
    options.gpr.sharp.sigma_lower_fraction;
p_star_pod_gpr_fix_hyperparameters = ...
    options.gpr.sharp.fix_hyperparameters;

collect_testing_shock_features = ...
    options.run.collect_testing_shock_features;
make_figure_handles_visible = ...
    options.output.make_figure_handles_visible;

%% ---- Check User Inputs -------------------------------------------------
cdf_integration_domain = sanitizeCDFIntegrationDomain(cdf_integration_domain);
eta_support_tol = sanitizeEtaSupportTolerance(eta_support_tol);
eta_normalization = sanitizeEtaNormalization(eta_normalization);
eta_guarded_row_peak_min_peak_fraction = sanitizePositiveScalar( ...
    eta_guarded_row_peak_min_peak_fraction, "eta_guarded_row_peak_min_peak_fraction");
eta_guarded_row_peak_min_width_sigma = sanitizePositiveScalar( ...
    eta_guarded_row_peak_min_width_sigma, "eta_guarded_row_peak_min_width_sigma");
eta_guarded_row_peak_transition_power = sanitizePositiveScalar( ...
    eta_guarded_row_peak_transition_power, "eta_guarded_row_peak_transition_power");
airfoil_interior_field_mode = sanitizeAirfoilInteriorFieldMode(airfoil_interior_field_mode);
alignment_transform_pca_mode = sanitizeAlignmentTransformPcaMode(alignment_transform_pca_mode);
alignment_axis_assignment_mode = sanitizeAlignmentAxisAssignmentMode(alignment_axis_assignment_mode);
shock_domain_half_width_major_sigma = sanitizePositiveScalar( ...
    shock_domain_half_width_major_sigma, "shock_domain_half_width_major_sigma");
alignment_axis_isotropy_ratio_tol = sanitizePositiveScalar( ...
    alignment_axis_isotropy_ratio_tol, "alignment_axis_isotropy_ratio_tol");
alignment_eta_power_pca_power = sanitizePositiveScalar( ...
    alignment_eta_power_pca_power, "alignment_eta_power_pca_power");
pstar_zero_line_threshold = sanitizePositiveScalar( ...
    pstar_zero_line_threshold, "pstar_zero_line_threshold");
alignment_anisotropic_box_L = sanitizeAlignmentAnisotropicBoxL( ...
    alignment_anisotropic_box_L);
reject_shock_centroid_outside_sector = sanitizeLogicalScalar( ...
    reject_shock_centroid_outside_sector, ...
    "reject_shock_centroid_outside_sector");
has_shock_s_integral_threshold = sanitizeOptionalNonnegativeScalar( ...
    has_shock_s_integral_threshold, "has_shock_s_integral_threshold");
if isempty(has_shock_s_integral_threshold)
    has_shock_s_integral_threshold = 0;
end
s_binary_trace_by_row = sanitizeSTraceByRowMode( ...
    s_binary_trace_by_row, "s_binary_trace_by_row");
alignment_shock_trace_source = sanitizeAlignmentShockTraceSource( ...
    alignment_shock_trace_source);
alignment_anisotropic_box = resolveAlignmentAnisotropicBox( ...
    alignment_anisotropic_box, alignment_transform_pca_mode);
alignment_anisotropic_box_scale_mode = sanitizeAlignmentAnisotropicBoxScaleMode( ...
    alignment_anisotropic_box_scale_mode);
options.output.show_gpr_surfaces = sanitizeLogicalScalar( ...
    options.output.show_gpr_surfaces, "show_gpr_surfaces");
options.output.show_manifold_comparison = sanitizeLogicalScalar( ...
    options.output.show_manifold_comparison, "show_manifold_comparison");
options.output.show_surface_error_figure = sanitizeLogicalScalar( ...
    options.output.show_surface_error_figure, "show_surface_error_figure");
options.output.show_indicator_integral_figure = sanitizeLogicalScalar( ...
    options.output.show_indicator_integral_figure, ...
    "show_indicator_integral_figure");
options.output.show_pod_diagnostics = sanitizeLogicalScalar( ...
    options.output.show_pod_diagnostics, "show_pod_diagnostics");
collect_testing_shock_features = sanitizeLogicalScalar( ...
    collect_testing_shock_features, "collect_testing_shock_features");
make_figure_handles_visible = sanitizeLogicalScalar( ...
    make_figure_handles_visible, "make_figure_handles_visible");
use_surface_pressure_extended_pod = sanitizeLogicalScalar( ...
    use_surface_pressure_extended_pod, "use_surface_pressure_extended_pod");
shock_feature_s_threshold = sanitizeOptionalNonnegativeScalar( ...
    shock_feature_s_threshold, "shock_feature_s_threshold");
if isempty(shock_feature_s_threshold)
    shock_feature_s_threshold = s_floor;
end
shock_feature_integral_threshold = sanitizeOptionalNonnegativeScalar( ...
    shock_feature_integral_threshold, "shock_feature_integral_threshold");
if isempty(shock_feature_integral_threshold)
    shock_feature_integral_threshold = 0;
end
shock_feature_jump_half_width = sanitizeOptionalNonnegativeScalar( ...
    shock_feature_jump_half_width, "shock_feature_jump_half_width");
alignment_transform_gpr_options = sanitizeAlignmentTransformGprOptions( ...
    alignment_transform_gpr_initial_length_scale, ...
    alignment_transform_gpr_initial_sigma_fraction, ...
    alignment_transform_gpr_sigma_lower_fraction, ...
    alignment_transform_gpr_fix_hyperparameters);
shock_presence_gpr_options = sanitizeGprOptions( ...
    shock_presence_gpr_initial_length_scale, ...
    shock_presence_gpr_initial_sigma_fraction, ...
    shock_presence_gpr_sigma_lower_fraction, ...
    shock_presence_gpr_fix_hyperparameters, ...
    "shock_presence_gpr");
p_tilde_pod_gpr_options = sanitizeGprOptions( ...
    p_tilde_pod_gpr_initial_length_scale, ...
    p_tilde_pod_gpr_initial_sigma_fraction, ...
    p_tilde_pod_gpr_sigma_lower_fraction, ...
    p_tilde_pod_gpr_fix_hyperparameters, ...
    "p_tilde_pod_gpr");
p_star_pod_gpr_options = sanitizeGprOptions( ...
    p_star_pod_gpr_initial_length_scale, ...
    p_star_pod_gpr_initial_sigma_fraction, ...
    p_star_pod_gpr_sigma_lower_fraction, ...
    p_star_pod_gpr_fix_hyperparameters, ...
    "p_star_pod_gpr");
if has_shock_s_threshold < s_floor
    fprintf("Note: has_shock_s_threshold %.4g is below s_floor %.4g, so s_floor controls the minimum detectable shock level.\n", ...
        has_shock_s_threshold, s_floor);
end

%% ---- Load Training Data -------------------------------------------------
fprintf("Loading CC training data ... ");
S_cc = load(mat_cc);
fprintf("done.\n");

S_rnd_params = load(mat_random, "Alpha", "Vinf");

Alpha_train = double(S_cc.Alpha(:));
Vinf_train  = double(S_cc.Vinf(:));
Mach_train  = Vinf_train / a_sound;
Alpha_test_all = double(S_rnd_params.Alpha(:));
Vinf_test_all = double(S_rnd_params.Vinf(:));
Mach_test_all = Vinf_test_all / a_sound;
p_unstructured_train     = double(S_cc.Pressure);
Mloc_train  = double(S_cc.Mach);
raw_Vx_train = double(S_cc.Vx);
raw_Vy_train = double(S_cc.Vy);

if isfield(S_cc, "Airfoil")
    af_xy = double(S_cc.Airfoil);
else
    S_rnd_geometry = load(mat_random, "Airfoil");
    if ~isfield(S_rnd_geometry, "Airfoil")
        error("Airfoil geometry not found in CC or random dataset.");
    end
    af_xy = double(S_rnd_geometry.Airfoil);
end
x_airfoil_raw = af_xy(:, 1);
y_airfoil_raw = af_xy(:, 2);
[x_airfoil, y_airfoil] = airfoilPatchPolygon(x_airfoil_raw, y_airfoil_raw);

%% ---- Valid Samples ------------------------------------------------------
valid_train = all(isfinite(p_unstructured_train), 2) & all(isfinite(Mloc_train), 2) & ...
              isfinite(Alpha_train) & isfinite(Mach_train) & ...
              Alpha_train >= alpha_min & Mach_train >= mach_min;
valid_train = limitLogicalSelection( ...
    valid_train, options.run.maximum_training_samples);
fprintf("%d / %d training samples retained.\n", ...
    sum(valid_train), numel(valid_train));

train_sample_id = find(valid_train);

p_unstructured_train     = p_unstructured_train(valid_train, :);
Mloc_train  = Mloc_train(valid_train, :);
raw_Vx_train = raw_Vx_train(valid_train, :);
raw_Vy_train = raw_Vy_train(valid_train, :);
Alpha_train = Alpha_train(valid_train);
Mach_train  = Mach_train(valid_train);
Vinf_train  = Vinf_train(valid_train);
valid_test = isfinite(Alpha_test_all) & isfinite(Mach_test_all) & ...
             Alpha_test_all >= alpha_min & Mach_test_all >= mach_min;

X_train_raw = double(S_cc.Xcoordinate(valid_train, :));
Y_train_raw = double(S_cc.Ycoordinate(valid_train, :));
clear S_cc S_rnd_params

n_train = size(p_unstructured_train, 1);
fprintf("Training samples (CC): %d\n\n", n_train);

velocity_contract_report = struct("training", struct(), "testing", struct());
if options.data.validate_velocity_contract
    contract_options = struct( ...
        "maximum_samples", options.data.maximum_contract_samples, ...
        "maximum_median_direction_error_deg", ...
            options.data.maximum_median_direction_error_deg, ...
        "maximum_median_speed_relative_error", ...
            options.data.maximum_median_speed_relative_error);
    velocity_contract_report.training = validateRAE2822VelocityContract( ...
        raw_Vx_train, raw_Vy_train, Alpha_train, Vinf_train, ...
        X_train_raw, Y_train_raw, contract_options);
    fprintf(['RAE2822 velocity contract: median outer-mesh direction ' ...
        'error %.3f deg; median speed error %.3g (%d samples).\n\n'], ...
        velocity_contract_report.training.median_direction_error_deg, ...
        velocity_contract_report.training.median_speed_relative_error, ...
        velocity_contract_report.training.valid_sample_count);
end

%% ---- Common Cartesian Grid For p, s, eta -------------------------------
xq = linspace(xgrid(1), xgrid(2), xgrid(3));
yq = linspace(ygrid(1), ygrid(2), ygrid(3));
[Xq, Yq] = ndgrid(xq, yq);
dx = xq(2) - xq(1);
dy = yq(2) - yq(1);
grid_label = sprintf("%dx%d", numel(xq), numel(yq));
nominal_cartesian_cell_width_c = (xgrid(2) - xgrid(1)) / xgrid(3);
sigma_cells = sigma / nominal_cartesian_cell_width_c;
g_sigma_operator = buildSmoothingKernel(g_sigma_kernel, sigma_cells);
eta_normalization_options = struct( ...
    "guarded_row_peak_min_peak_fraction", eta_guarded_row_peak_min_peak_fraction, ...
    "guarded_row_peak_min_width", eta_guarded_row_peak_min_width_sigma * sigma, ...
    "guarded_row_peak_transition_power", eta_guarded_row_peak_transition_power);

fprintf("Reference Gaussian sigma: %.4g c = %.4g Cartesian cells.\n", ...
    sigma, sigma_cells);
fprintf("g_sigma kernel: %s, support radius %.4g cells, discrete radial second moment %.4g cells^2.\n", ...
    char(g_sigma_operator.display_name), g_sigma_operator.support_radius_cells, ...
    g_sigma_operator.radial_second_moment_cells);
fprintf("CDF integration domain: %s.\n", char(cdf_integration_domain));

cache_directory = string(options.paths.cache_directory);
if isAbsolutePath(cache_directory)
    cartesian_dir = cache_directory;
else
    cartesian_dir = resolveProjectPath(cache_directory);
end
if ~exist(cartesian_dir, "dir")
    mkdir(cartesian_dir);
end
fprintf("Cartesian cache directory: %s\n", cartesian_dir);
fprintf("Cartesian cache grid: %s; coordinate scale key Re=%.6g, nu=%.6g\n\n", ...
    grid_label, Re, nu);

inside_airfoil = inpolygon(Xq, Yq, x_airfoil, y_airfoil);

%% ---- Build s Snapshots --------------------------------------------------
[s_train_raw, p_cart_train, flow_ux_train, flow_uy_train] = ...
    buildRawSFieldSnapshots( ...
        cartesian_dir, train_sample_id, Alpha_train, Mach_train, Vinf_train, ...
        p_unstructured_train, Mloc_train, raw_Vx_train, raw_Vy_train, ...
        X_train_raw, Y_train_raw, ...
        Xq, Yq, dx, dy, inside_airfoil, grid_label, Re, nu, ...
        mach_gate_center, mach_gate_width, p_scale_floor_rel, ...
        airfoil_interior_field_mode, shock_ref_fraction, s_floor);
clear p_unstructured_train Mloc_train raw_Vx_train raw_Vy_train X_train_raw Y_train_raw

sector_defs = buildShockSectorDefinitions(Xq, Yq);
sector_defs = applyEtaSurfaceBridgeFlags(sector_defs, eta_surface_bridge_by_sector);
sector_defs = expandShockSectorDefinitions(sector_defs, max_shocks_per_sector);
for sector_idx = 1:numel(sector_defs)
    sector_defs(sector_idx).sector_index = sector_idx;
end
[s_train_raw, sector_defs, has_shock_sector_train, shock_integral_rejection_count] = detectSectorShockPresence( ...
    s_train_raw, Xq, inside_airfoil, sector_defs, has_shock_s_threshold, ...
    has_shock_s_integral_threshold, dx, dy);
s_train = applyTraceByYLineModeToSnapshots( ...
    s_train_raw, size(Xq), inside_airfoil, s_binary_trace_by_row);
if alignment_shock_trace_source == "trace"
    s_alignment_train = s_train;
else
    s_alignment_train = s_train_raw;
end
has_any_shock_train = any(has_shock_sector_train, 2);

fprintf("Detected shocked training cases: %d total.\n", sum(has_any_shock_train));
if has_shock_s_integral_threshold > 0
    fprintf("Rejected %d sector-sample shocks with integral(s) below %.6g.\n", ...
        shock_integral_rejection_count, has_shock_s_integral_threshold);
end
fprintf("s eta/display row-trace mode: %s.\n", string(s_binary_trace_by_row));
fprintf("Alignment s source: %s.\n", string(alignment_shock_trace_source));
for sector_idx = 1:numel(sector_defs)
    fprintf("  %-18s: %d shocked samples\n", ...
        sector_defs(sector_idx).display_name, sum(has_shock_sector_train(:, sector_idx)));
end
fprintf("\n");

%% ---- Mollified p_tilde + p_star Training Fields -------------------
[p_tilde_train, ~, eta_train, p_star_l_train, eta_l_train] = buildMollifiedPressureTrainingSnapshots( ...
    p_cart_train, s_train, inside_airfoil, g_sigma_operator, ...
    size(Xq), xq, Yq, dx, dy, ...
    sector_defs, has_shock_sector_train, cdf_integration_domain, ...
    eta_support_tol, eta_normalization, airfoil_interior_field_mode, ...
    eta_normalization_options);

S_rnd_pressure = load(mat_random, "Pressure", "Mach", "Vx", "Vy", "Xcoordinate", "Ycoordinate");
valid_test = valid_test & all(isfinite(S_rnd_pressure.Pressure), 2) & ...
             all(isfinite(S_rnd_pressure.Mach), 2) & ...
             all(isfinite(S_rnd_pressure.Vx), 2) & ...
             all(isfinite(S_rnd_pressure.Vy), 2);
valid_test = limitLogicalSelection( ...
    valid_test, options.run.maximum_testing_samples);
test_sample_id = find(valid_test);
Alpha_test = Alpha_test_all(valid_test);
Mach_test = Mach_test_all(valid_test);
Vinf_test = Vinf_test_all(valid_test);
fprintf("%d / %d test samples retained.\n", sum(valid_test), numel(valid_test));
if options.data.validate_velocity_contract
    velocity_contract_report.testing = validateRAE2822VelocityContract( ...
        double(S_rnd_pressure.Vx(valid_test, :)), ...
        double(S_rnd_pressure.Vy(valid_test, :)), ...
        Alpha_test, Vinf_test, ...
        double(S_rnd_pressure.Xcoordinate(valid_test, :)), ...
        double(S_rnd_pressure.Ycoordinate(valid_test, :)), ...
        contract_options);
    fprintf(['RAE2822 testing velocity contract: median outer-mesh ' ...
        'direction error %.3f deg; median speed error %.3g (%d samples).\n'], ...
        velocity_contract_report.testing.median_direction_error_deg, ...
        velocity_contract_report.testing.median_speed_relative_error, ...
        velocity_contract_report.testing.valid_sample_count);
end
p_cart_test = buildCartesianPressureSnapshots( ...
    cartesian_dir, "random", test_sample_id, Alpha_test, Mach_test, Vinf_test, ...
    double(S_rnd_pressure.Pressure(valid_test, :)), ...
    double(S_rnd_pressure.Mach(valid_test, :)), ...
    double(S_rnd_pressure.Vx(valid_test, :)), ...
    double(S_rnd_pressure.Vy(valid_test, :)), ...
    double(S_rnd_pressure.Xcoordinate(valid_test, :)), ...
    double(S_rnd_pressure.Ycoordinate(valid_test, :)), ...
    Xq, Yq, inside_airfoil, grid_label, Re, nu, airfoil_interior_field_mode);
clear S_rnd_pressure

%% ---- Align Detected Shock Fields ---------------------------------------
shock_domain_num_points = max(3, round(50 * shock_domain_half_width_major_sigma));
x_local = linspace(-1, 1, shock_domain_num_points);
y_local = x_local;
[X_local, Y_local] = ndgrid(x_local, y_local);
fprintf("Alignment-transform PCA mode: %s.\n", ...
    alignmentTransformPcaModeLabel(alignment_transform_pca_mode));
fprintf("Alignment-axis assignment mode: %s.\n", ...
    alignmentAxisAssignmentModeLabel(alignment_axis_assignment_mode));
fprintf("Alignment-axis near-isotropy ratio tolerance: %.4g.\n", ...
    alignment_axis_isotropy_ratio_tol);
fprintf("Alignment eta-power PCA power: %.4g.\n", ...
    alignment_eta_power_pca_power);
fprintf("Alignment anisotropic box: %s.\n", string(alignment_anisotropic_box));
fprintf("Alignment anisotropic box relative multipliers [perp, parallel]: [%.4g, %.4g].\n", ...
    alignment_anisotropic_box_L(1), alignment_anisotropic_box_L(2));
fprintf("Alignment anisotropic box scale mode: %s.\n", ...
    string(alignment_anisotropic_box_scale_mode));
aligned_sectors = cell(1, numel(sector_defs));
for sector_idx = 1:numel(sector_defs)
    aligned_sectors{sector_idx} = collectAlignedShockSnapshots( ...
        s_alignment_train, p_cart_train, p_star_l_train, eta_l_train, flow_ux_train, flow_uy_train, ...
        alignment_transform_pca_mode, alignment_axis_assignment_mode, ...
        alignment_axis_isotropy_ratio_tol, alignment_eta_power_pca_power, ...
        pstar_zero_line_threshold, alignment_anisotropic_box, ...
        alignment_anisotropic_box_L, alignment_anisotropic_box_scale_mode, ...
        Alpha_train, Mach_train, train_sample_id, Xq, Yq, ...
        sector_defs(sector_idx).mask, has_shock_sector_train(:, sector_idx), ...
        sector_defs(sector_idx), X_local, Y_local, ...
        shock_domain_half_width_major_sigma);
    aligned_sectors{sector_idx}.source_sector_index = ...
        repmat(sector_idx, aligned_sectors{sector_idx}.n_snapshots, 1);
end

fprintf("Aligned shock snapshots by sector:\n");
for sector_idx = 1:numel(aligned_sectors)
    fprintf("  %-18s: %d aligned snapshots\n", ...
        sector_defs(sector_idx).display_name, aligned_sectors{sector_idx}.n_snapshots);
end
fprintf("Alignment box scale summary by sector:\n");
for sector_idx = 1:numel(aligned_sectors)
    metadata = aligned_sectors{sector_idx}.metadata;
    if isempty(metadata)
        fprintf("  %-18s: anisotropic=%s; no aligned snapshots\n", ...
            sector_defs(sector_idx).display_name, string(alignment_anisotropic_box));
        continue;
    end
    L_perp_values = NaN(size(metadata));
    L_parallel_values = NaN(size(metadata));
    for metadata_idx = 1:numel(metadata)
        [L_perp_values(metadata_idx), L_parallel_values(metadata_idx)] = ...
            anisotropicAlignmentBoxScales( ...
                metadata(metadata_idx), shock_domain_half_width_major_sigma, ...
                alignment_anisotropic_box_L, alignment_anisotropic_box_scale_mode);
    end
    fprintf("  %-18s: anisotropic=%s; scale_mode=%s; median L_perp %.4g, L_parallel %.4g\n", ...
        sector_defs(sector_idx).display_name, string(alignment_anisotropic_box), ...
        string(alignment_anisotropic_box_scale_mode), ...
        median(L_perp_values, "omitnan"), median(L_parallel_values, "omitnan"));
end
if alignment_transform_pca_mode == "pstar_zero_line"
    fprintf("pstar_zero_line asymmetry diagnostics by sector:\n");
    for sector_idx = 1:numel(aligned_sectors)
        metadata = aligned_sectors{sector_idx}.metadata;
        if isempty(metadata)
            continue;
        end
        lobe_angle = [metadata.lobe_segment_angle];
        sigma_perp = [metadata.sigma_normal];
        half_lobe_separation = 0.5 * [metadata.lobe_separation];
        valid = isfinite(lobe_angle) & isfinite(sigma_perp) & ...
            isfinite(half_lobe_separation) & half_lobe_separation > 0;
        if ~any(valid)
            continue;
        end
        scale_ratio = sigma_perp(valid) ./ half_lobe_separation(valid);
        fprintf("  %-18s: median lobe angle %.2f deg; median sigma_perp %.4g vs 0.5*lobe_sep %.4g (ratio %.3g)\n", ...
            sector_defs(sector_idx).display_name, median(lobe_angle(valid), "omitnan"), ...
            median(sigma_perp(valid), "omitnan"), ...
            median(half_lobe_separation(valid), "omitnan"), ...
            median(scale_ratio, "omitnan"));
    end
end
fprintf("\n");

%% ---- Sector Footprints + GPR Placement Surrogates -----------------------
sector_models = cell(1, numel(sector_defs));
for sector_idx = 1:numel(sector_defs)
    sector_models{sector_idx} = buildAlignedSectorModel( ...
        aligned_sectors{sector_idx}, Alpha_train, Mach_train, ...
        has_shock_sector_train(:, sector_idx), alignment_transform_gpr_options, ...
        shock_presence_gpr_options);
end

surface_pod_context = buildAirfoilSurfacePodContext( ...
    Xq, Yq, inside_airfoil, x_airfoil, y_airfoil);
p_tilde_surface_train = [];
if use_surface_pressure_extended_pod
    fprintf("\nUsing airfoil-surface-pressure extended POD for p_tilde and aligned p_star reconstructions.\n");
    p_tilde_surface_train = sampleSnapshotMatrixOnAirfoilSurface( ...
        p_tilde_train, size(Xq), surface_pod_context);
end

fprintf("\nTraining global POD-GPR for mollified pressure p_tilde.\n");
p_tilde_pod_model = trainPodGprModel( ...
    p_tilde_train, [Alpha_train, Mach_train], p_tilde_pod_energy_tol, ...
    p_tilde_pod_n_modes_max, "mollified pressure p_tilde", p_tilde_pod_gpr_options, ...
    p_tilde_surface_train, "airfoil surface p_tilde");

fprintf("\nTraining per-sector POD-GPR models for aligned p_star corrections.\n");
for sector_idx = 1:numel(sector_models)
    sector_models{sector_idx} = addAlignedPStarPodToSectorModel( ...
        sector_models{sector_idx}, aligned_sectors{sector_idx}, p_star_l_train, train_sample_id, ...
        Xq, Yq, X_local, Y_local, ...
        p_star_pod_energy_tol, p_star_pod_n_modes_max, p_star_pod_gpr_options, ...
        use_surface_pressure_extended_pod, surface_pod_context);
end

model = struct();
model.sector_models = sector_models;
model.p_tilde_pod_model = p_tilde_pod_model;
model.p_star_component_decomposition = "eta_l";
model.Xq = Xq;
model.Yq = Yq;
model.inside_airfoil = inside_airfoil;
model.x_airfoil = x_airfoil;
model.y_airfoil = y_airfoil;
model.a_sound = a_sound;
model.sigma = sigma;
model.alpha_range = dataSliderRange(Alpha_train, Alpha_test);
model.mach_range = dataSliderRange(Mach_train, Mach_test);
model.alpha_initial = median(Alpha_train(has_any_shock_train));
model.mach_initial = median(Mach_train(has_any_shock_train));
model.training_alpha = Alpha_train;
model.training_mach = Mach_train;
model.testing_alpha = Alpha_test;
model.testing_mach = Mach_test;
model.testing_sample_id = test_sample_id;
model.p_cart_test = p_cart_test;
model.training_sample_id = train_sample_id;
model.p_cart_train = p_cart_train;
model.use_surface_pressure_extended_pod = use_surface_pressure_extended_pod;
model.surface_pod_context = surface_pod_context;
model.s_train_raw = s_train_raw;
model.s_train = s_train;
model.flow_ux_train = flow_ux_train;
model.flow_uy_train = flow_uy_train;
model.has_shock_sector = has_shock_sector_train;
model.s_floor = s_floor;
model.has_shock_s_threshold = has_shock_s_threshold;
model.has_shock_s_integral_threshold = has_shock_s_integral_threshold;
model.shock_feature_s_threshold = shock_feature_s_threshold;
model.shock_feature_integral_threshold = shock_feature_integral_threshold;
model.shock_feature_jump_half_width = shock_feature_jump_half_width;
model.s_binary_trace_by_row = s_binary_trace_by_row;
model.alignment_shock_trace_source = alignment_shock_trace_source;
model.alignment_transform_pca_mode = alignment_transform_pca_mode;
model.alignment_axis_assignment_mode = alignment_axis_assignment_mode;
model.alignment_axis_isotropy_ratio_tol = alignment_axis_isotropy_ratio_tol;
model.alignment_eta_power_pca_power = alignment_eta_power_pca_power;
model.pstar_zero_line_threshold = pstar_zero_line_threshold;
model.alignment_anisotropic_box = alignment_anisotropic_box;
model.alignment_anisotropic_box_L = alignment_anisotropic_box_L;
model.alignment_anisotropic_box_scale_mode = alignment_anisotropic_box_scale_mode;
model.reject_shock_centroid_outside_sector = ...
    reject_shock_centroid_outside_sector;
model.principal_axis_std_scale = principal_axis_std_scale;
model.g_sigma_operator = g_sigma_operator;
model.cdf_integration_domain = cdf_integration_domain;
model.eta_support_tol = eta_support_tol;
model.eta_normalization = eta_normalization;
model.eta_normalization_options = eta_normalization_options;
model.airfoil_interior_field_mode = airfoil_interior_field_mode;
model.dx = dx;
model.dy = dy;
model.make_figure_handles_visible = make_figure_handles_visible;
model.data_contract = rae2822DataContract();
model.data_preparation = data_preparation;
model.velocity_contract_report = velocity_contract_report;

compatibility_train_data = buildCompatibilityTrainData( ...
    p_cart_train, p_tilde_train, s_train_raw, s_train, eta_train, eta_l_train, p_star_l_train, ...
    flow_ux_train, flow_uy_train, Alpha_train, Mach_train, ...
    Xq, Yq, dx, dy, size(Xq));

if collect_testing_shock_features
    model.testing_shock_features = collectTestingShockFeatureResults(model);
end

model.options = options;
model.indicator_definition = "positive directional pressure gradient";

if options.run.train_standard_baseline
    fprintf("\nTraining standard pressure POD--GPR baseline.\n");
    standard_gpr_options = sanitizeGprOptions( ...
        options.gpr.standard.initial_length_scale, ...
        options.gpr.standard.initial_sigma_fraction, ...
        options.gpr.standard.sigma_lower_fraction, ...
        options.gpr.standard.fix_hyperparameters, ...
        "standard_pod_gpr");
    model.standard_pod_model = trainPodGprModel( ...
        p_cart_train, [Alpha_train, Mach_train], ...
        options.pod.standard_energy, options.pod.standard_max_modes, ...
        "standard pressure", standard_gpr_options, [], "");
else
    model.standard_pod_model = [];
end

artifacts = struct();
artifacts.options = options;
artifacts.data_contract = model.data_contract;
artifacts.data_preparation = data_preparation;
artifacts.velocity_contract_report = velocity_contract_report;
artifacts.grid = struct("x", xq, "y", yq, "X", Xq, "Y", Yq, ...
    "dx", dx, "dy", dy, "inside_airfoil", inside_airfoil);
artifacts.sector_definitions = sector_defs;
artifacts.aligned_sectors = aligned_sectors;
artifacts.training = struct( ...
    "sample_id", train_sample_id, "alpha", Alpha_train, "mach", Mach_train, ...
    "pressure", p_cart_train, "indicator_raw", s_train_raw, ...
    "indicator_trace", s_train, "eta", eta_train, ...
    "eta_components", {eta_l_train}, ...
    "sharp_components", {p_star_l_train}, ...
    "mollified_pressure", p_tilde_train, ...
    "shock_presence", has_shock_sector_train);
artifacts.testing = struct( ...
    "sample_id", test_sample_id, "alpha", Alpha_test, "mach", Mach_test, ...
    "pressure", p_cart_test);
artifacts.compatibility = compatibility_train_data;

results = struct();
if options.run.compute_errors
    results.mollified_sharp.training = ...
        evaluatePredictionErrorSet(model, "training", true);
    results.mollified_sharp.testing = ...
        evaluatePredictionErrorSet(model, "testing", true);
    if ~isempty(model.standard_pod_model)
        results.standard.training = evaluateStandardPODModel(model, "training");
        results.standard.testing = evaluateStandardPODModel(model, "testing");
    end
end
if isfield(model, "testing_shock_features")
    results.mollified_sharp.shock_features = model.testing_shock_features;
end

if options.output.show_pod_diagnostics
    plotPodSpectrumAndModeDiagnostics(model);
end
if options.output.show_indicator_integral_figure
    plotShockIndicatorIntegralDiagnostics(model);
end
if options.output.show_manifold_comparison
    plotRawVsMollifiedPodManifoldComparison(model, p_cart_train, p_tilde_train);
end
if options.output.open_model_explorer
    launchMollifiedPressureGui(model);
end
if options.output.open_decomposition_explorer
    openCompatibilityFigure(model, compatibility_train_data, sector_defs);
end
if options.output.open_error_figure
    openErrorFigure(model, options.output.show_surface_error_figure);
end
if options.output.show_gpr_surfaces
    openGprTrainingSummaryFigure(model);
end
exposeAllFigureHandles(options.output.make_figure_handles_visible);
end
