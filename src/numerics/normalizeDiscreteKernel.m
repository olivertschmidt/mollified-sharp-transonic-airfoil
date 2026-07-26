function kernel = normalizeDiscreteKernel(kernel)
    kernel(~isfinite(kernel) | kernel < 0) = 0;
    kernel_sum = sum(kernel(:));
    if ~(isfinite(kernel_sum) && kernel_sum > 0)
        error("Smoothing kernel has zero finite mass.");
    end
    kernel = kernel / kernel_sum;
end
