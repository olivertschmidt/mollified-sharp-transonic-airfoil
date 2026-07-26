function report = validateRAE2822VelocityContract( ...
        raw_Vx, raw_Vy, alpha_deg, Vinf, X, Y, options)
%VALIDATERAE2822VELOCITYCONTRACT Check far-field direction and speed.
%
% The outer mesh is defined sample-by-sample by nodes at least 80 percent of
% the maximum radius about the coordinate median. A percentile criterion is
% inappropriate for this strongly clustered CFD mesh because most nodes lie
% near the airfoil. Direction is compared with [cos(alpha), sin(alpha)] and
% speed with Vinf.

if nargin < 7 || isempty(options)
    options = struct();
end
if ~isfield(options, "maximum_samples") || isempty(options.maximum_samples)
    options.maximum_samples = Inf;
end
if ~isfield(options, "maximum_median_direction_error_deg")
    options.maximum_median_direction_error_deg = 5;
end
if ~isfield(options, "maximum_median_speed_relative_error")
    options.maximum_median_speed_relative_error = 0.1;
end

n_samples = size(raw_Vx, 1);
if any([size(raw_Vy, 1), size(X, 1), size(Y, 1)] ~= n_samples) || ...
        numel(alpha_deg) ~= n_samples || numel(Vinf) ~= n_samples
    error("RAE2822:ContractSampleMismatch", ...
        "Velocity, coordinate, Alpha, and Vinf sample counts must agree.");
end

sample_indices = 1:n_samples;
if isfinite(options.maximum_samples) && options.maximum_samples < n_samples
    count = max(1, floor(options.maximum_samples));
    sample_indices = unique(round(linspace(1, n_samples, count)));
end

direction_error_deg = NaN(numel(sample_indices), 1);
speed_relative_error = NaN(numel(sample_indices), 1);
for k = 1:numel(sample_indices)
    i = sample_indices(k);
    x = double(X(i, :));
    y = double(Y(i, :));
    [velocity_x, velocity_y] = adaptRAE2822Velocity( ...
        double(raw_Vx(i, :)), double(raw_Vy(i, :)));
    finite = isfinite(x) & isfinite(y) & isfinite(velocity_x) & ...
        isfinite(velocity_y);
    if nnz(finite) < 10 || ~(isfinite(Vinf(i)) && Vinf(i) > 0)
        continue;
    end

    x_center = median(x(finite));
    y_center = median(y(finite));
    radius = hypot(x - x_center, y - y_center);
    radius_threshold = 0.8 * max(radius(finite));
    outer = finite & radius >= radius_threshold;
    mean_velocity = [median(velocity_x(outer), "omitnan"), ...
        median(velocity_y(outer), "omitnan")];
    speed = norm(mean_velocity);
    if ~(isfinite(speed) && speed > eps)
        continue;
    end

    measured_direction = mean_velocity / speed;
    expected_direction = [cosd(alpha_deg(i)), sind(alpha_deg(i))];
    direction_error_deg(k) = acosd(min(1, max(-1, ...
        dot(measured_direction, expected_direction))));
    speed_relative_error(k) = abs(speed - Vinf(i)) / Vinf(i);
end

report = struct();
report.contract = rae2822DataContract();
report.sample_indices = sample_indices(:);
report.direction_error_deg = direction_error_deg;
report.speed_relative_error = speed_relative_error;
report.valid_sample_count = nnz(isfinite(direction_error_deg) & ...
    isfinite(speed_relative_error));
report.median_direction_error_deg = median(direction_error_deg, "omitnan");
report.maximum_direction_error_deg = max(direction_error_deg, [], "omitnan");
report.median_speed_relative_error = median(speed_relative_error, "omitnan");
report.maximum_speed_relative_error = max(speed_relative_error, [], "omitnan");

if report.valid_sample_count == 0
    error("RAE2822:VelocityContractNoValidSamples", ...
        "No valid outer-mesh samples were available for validation.");
end
if report.median_direction_error_deg > ...
        options.maximum_median_direction_error_deg
    error("RAE2822:VelocityDirectionContractFailed", ...
        "Median far-field direction error %.3f deg exceeds %.3f deg.", ...
        report.median_direction_error_deg, ...
        options.maximum_median_direction_error_deg);
end
if report.median_speed_relative_error > ...
        options.maximum_median_speed_relative_error
    error("RAE2822:VelocityMagnitudeContractFailed", ...
        "Median far-field speed error %.3g exceeds %.3g.", ...
        report.median_speed_relative_error, ...
        options.maximum_median_speed_relative_error);
end
end
