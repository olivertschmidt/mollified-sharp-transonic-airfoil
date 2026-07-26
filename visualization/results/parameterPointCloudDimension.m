function dim = parameterPointCloudDimension(points)
    if size(points, 1) < 2
        dim = 0;
        return;
    end

    centered = points - mean(points, 1);
    singular_values = svd(centered, "econ");
    if isempty(singular_values)
        dim = 0;
        return;
    end

    tol = max(size(centered)) * eps(max(singular_values(1), 1));
    dim = sum(singular_values > tol);
end
