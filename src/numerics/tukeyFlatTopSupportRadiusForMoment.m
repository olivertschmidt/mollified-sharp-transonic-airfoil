function support_radius_cells = tukeyFlatTopSupportRadiusForMoment(reference_sigma_cells, plateau_fraction)
    target_moment = 2 * reference_sigma_cells^2;
    support_radius_cells = reference_sigma_cells;
    while discreteKernelRadialSecondMoment(tukeyFlatTopKernel( ...
            support_radius_cells, plateau_fraction)) < target_moment
        support_radius_cells = 1.25 * support_radius_cells;
    end

    lower_radius = 0;
    upper_radius = support_radius_cells;
    for iter = 1:32
        mid_radius = 0.5 * (lower_radius + upper_radius);
        mid_moment = discreteKernelRadialSecondMoment(tukeyFlatTopKernel( ...
            mid_radius, plateau_fraction));
        if mid_moment < target_moment
            lower_radius = mid_radius;
        else
            upper_radius = mid_radius;
        end
    end
    support_radius_cells = upper_radius;
end
