function moment = discreteKernelRadialSecondMoment(kernel)
    center = (size(kernel) + 1) / 2;
    [I, J] = ndgrid((1:size(kernel, 1)) - center(1), (1:size(kernel, 2)) - center(2));
    moment = sum((I.^2 + J.^2) .* kernel, "all");
end
