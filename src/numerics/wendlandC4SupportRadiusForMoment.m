function support_radius_cells = wendlandC4SupportRadiusForMoment(reference_sigma_cells)
    target_moment = 2 * reference_sigma_cells^2;
    support_radius_cells = reference_sigma_cells * sqrt(132 / 7);
    while discreteKernelRadialSecondMoment(wendlandC4Kernel(support_radius_cells)) < target_moment
        support_radius_cells = 1.25 * support_radius_cells;
    end

    lower_radius = 0;
    upper_radius = support_radius_cells;
    for iter = 1:32
        mid_radius = 0.5 * (lower_radius + upper_radius);
        mid_moment = discreteKernelRadialSecondMoment(wendlandC4Kernel(mid_radius));
        if mid_moment < target_moment
            lower_radius = mid_radius;
        else
            upper_radius = mid_radius;
        end
    end
    support_radius_cells = upper_radius;
end
