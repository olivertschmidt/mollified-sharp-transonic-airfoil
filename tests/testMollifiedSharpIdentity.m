function testMollifiedSharpIdentity()
%TESTMOLLIFIEDSHARPIDENITY Verify exact additive reconstruction.

x = linspace(-0.5, 1.5, 151);
y = linspace(-0.6, 0.6, 81);
[X, Y] = ndgrid(x, y);
dx = x(2) - x(1);
dy = y(2) - y(1);
shock_location = 0.45 + 0.08 * Y;
pressure = 0.2 * X + 1.4 * double(X >= shock_location);
indicator = zeros(size(X));
for j = 1:numel(y)
    [~, i] = min(abs(x - shock_location(1, j)));
    indicator(i, j) = 1;
end

invalid = false(size(X));
region = true([size(X), 1]);
side = true([size(X), 1]);
definition = makeShockSectorDefinition( ...
    "synthetic", "synthetic", true(size(X)), [0.8, 0.1, 0.1]);
kernel = buildSmoothingKernel("wendland_c4", 0.075 / dx);
denominator = maskedKernelDenominator(kernel, invalid);

[p_tilde, p_star, ~, components] = mollifyPressureCDF( ...
    pressure, indicator, kernel, invalid, x, Y, dx, dy, region, side, ...
    "local_support", 1e-3, "row_peak", definition, "nearest", ...
    denominator, struct());

relative_identity_error = norm(pressure(:) - p_tilde(:) - p_star(:)) / ...
    norm(pressure(:));
relative_component_error = norm(p_star(:) - components(:)) / ...
    max(norm(p_star(:)), eps);
assert(relative_identity_error < 1e-10);
assert(relative_component_error < 1e-8);
end
