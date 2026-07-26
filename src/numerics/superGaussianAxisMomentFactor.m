function moment_factor = superGaussianAxisMomentFactor(order)
    moment_factor = 2^(2 / order - 1) * gamma(4 / order) / gamma(2 / order);
end
