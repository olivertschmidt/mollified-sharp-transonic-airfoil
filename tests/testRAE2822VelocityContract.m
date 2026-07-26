function testRAE2822VelocityContract()
%TESTRAE2822VELOCITYCONTRACT Lock the Catalani raw-to-physical mapping.

x = linspace(-2, 2, 31);
y = linspace(-1.5, 1.5, 27);
[X, Y] = ndgrid(x, y);
alpha = [12; -7];
Vinf = [238; 271];

physical_x = zeros(2, numel(X));
physical_y = zeros(2, numel(X));
for i = 1:2
    physical_x(i, :) = Vinf(i) * cosd(alpha(i));
    physical_y(i, :) = Vinf(i) * sind(alpha(i));
end
raw_Vx = physical_y;
raw_Vy = physical_x;
X_samples = repmat(X(:)', 2, 1);
Y_samples = repmat(Y(:)', 2, 1);

[adapted_x, adapted_y, contract] = adaptRAE2822Velocity(raw_Vx, raw_Vy);
assert(isequal(adapted_x, physical_x));
assert(isequal(adapted_y, physical_y));
assert(contract.raw_x_velocity_field == "Vy");
assert(contract.raw_y_velocity_field == "Vx");
assert(contract.coordinate_units_raw == "m");
assert(contract.velocity_units == "m/s");
assert(contract.pressure_units == "Pa");
assert(contract.mach_units == "dimensionless");
assert(contains(contract.cartesian_layout, "dimension 1 is x"));

report = validateRAE2822VelocityContract( ...
    raw_Vx, raw_Vy, alpha, Vinf, X_samples, Y_samples);
assert(report.median_direction_error_deg < 1e-10);
assert(report.median_speed_relative_error < 1e-12);

% Verify that the source-field mapping and ndgrid gradient recover the
% physical directional derivative exactly.
p = 2 * X + 3 * Y;
M = 1.2 * ones(size(X));
[velocity_x, velocity_y] = adaptRAE2822Velocity( ...
    4 * ones(size(X)), 3 * ones(size(X)));
actual = computeShockIndicatorScore( ...
    p, M, velocity_x, velocity_y, x(2) - x(1), y(2) - y(1), ...
    false(size(X)), 0.99, 0.5, 1e-10);
reference = computeShockIndicatorScore( ...
    p, M, 3 * ones(size(X)), 4 * ones(size(X)), ...
    x(2) - x(1), y(2) - y(1), false(size(X)), ...
    0.99, 0.5, 1e-10);
relative_error = norm(actual(:) - reference(:)) / norm(reference(:));
assert(relative_error < 1e-14);
end
