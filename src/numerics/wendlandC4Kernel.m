function kernel = wendlandC4Kernel(support_radius_cells)
    support_radius_cells = max(support_radius_cells, eps);
    radius_cells = max(1, ceil(support_radius_cells));
    [I, J] = ndgrid(-radius_cells:radius_cells, -radius_cells:radius_cells);
    rho = hypot(I, J) / support_radius_cells;
    q = max(1 - rho, 0);
    kernel = q.^6 .* (35 * rho.^2 + 18 * rho + 3);
    kernel(rho > 1) = 0;
    kernel = normalizeDiscreteKernel(kernel);
end
