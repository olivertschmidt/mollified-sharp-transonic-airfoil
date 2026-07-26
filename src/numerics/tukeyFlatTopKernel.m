function kernel = tukeyFlatTopKernel(support_radius_cells, plateau_fraction)
    support_radius_cells = max(support_radius_cells, eps);
    plateau_fraction = min(max(double(plateau_fraction), 0), 1);
    radius_cells = max(1, ceil(support_radius_cells));
    [I, J] = ndgrid(-radius_cells:radius_cells, -radius_cells:radius_cells);
    rho = hypot(I, J) / support_radius_cells;
    kernel = zeros(size(rho));
    kernel(rho <= plateau_fraction) = 1;
    taper_mask = rho > plateau_fraction & rho <= 1;
    if plateau_fraction < 1
        taper_coordinate = (rho(taper_mask) - plateau_fraction) / (1 - plateau_fraction);
        kernel(taper_mask) = 0.5 * (1 + cos(pi * taper_coordinate));
    end
    kernel = normalizeDiscreteKernel(kernel);
end
