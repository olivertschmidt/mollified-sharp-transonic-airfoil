function [centroid, e_major, e_minor, lambda_major, lambda_minor] = computeWeightedPca(Xq, Yq, weights)
    weight_values = weights(:);
    mass = sum(weight_values);
    centroid = [sum(weight_values .* Xq(:)) / mass, sum(weight_values .* Yq(:)) / mass];
    dx_i = Xq(:) - centroid(1);
    dy_i = Yq(:) - centroid(2);
    C = [sum(weight_values .* dx_i.^2), sum(weight_values .* dx_i .* dy_i); ...
         sum(weight_values .* dx_i .* dy_i), sum(weight_values .* dy_i.^2)] / mass;

    [V, D] = eig((C + C') / 2);
    [lambda, order] = sort(max(diag(D), 0), "descend");
    V = V(:, order);
    e_major = V(:, 1)';
    e_minor = V(:, 2)';
    lambda_major = lambda(1);
    lambda_minor = lambda(2);
end
