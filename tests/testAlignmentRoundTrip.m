function testAlignmentRoundTrip()
%TESTALIGNMENTROUNDTRIP Check the local-to-physical coordinate mapping.

x = linspace(-1, 1, 161);
y = linspace(-1, 1, 151);
[X, Y] = ndgrid(x, y);
angle = 25 * pi / 180;
normal = [cos(angle), sin(angle)];
tangent = [-sin(angle), cos(angle)];
center = [0.15, -0.10];
dx = X - center(1);
dy = Y - center(2);
normal_coordinate = dx * normal(1) + dy * normal(2);
tangent_coordinate = dx * tangent(1) + dy * tangent(2);
field = exp(-(normal_coordinate / 0.08).^2 ...
    - (tangent_coordinate / 0.28).^2);

info = emptyAlignmentMetadata();
info.anchor = center;
info.centroid = center;
info.minor_axis = normal;
info.major_axis = tangent;
info.lambda_minor = 0.08^2;
info.lambda_major = 0.28^2;
info.sigma_minor = 0.08;
info.sigma_major = 0.28;

local = linspace(-1, 1, 121);
[Xlocal, Ylocal] = ndgrid(local, local);
aligned = alignPhysicalFieldToLocalGrid( ...
    field, X, Y, info, Xlocal, Ylocal, 3, true, [1, 1], ...
    "independent");

sector_model = struct( ...
    "X_local", Xlocal, "Y_local", Ylocal, ...
    "shock_domain_half_width_major_sigma", 3, ...
    "alignment_anisotropic_box", true, ...
    "alignment_anisotropic_box_L", [1, 1], ...
    "alignment_anisotropic_box_scale_mode", "independent");
reconstructed = evaluateAlignedFieldOnPhysicalGrid( ...
    aligned, sector_model, info, X, Y);
mask = field > 1e-3;
relative_error = norm(reconstructed(mask) - field(mask)) / norm(field(mask));
assert(relative_error < 0.04);
end
