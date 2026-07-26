function [eta_l_components, eta_total] = partitionEtaPrimeComponents(eta_prime_components)
    eta_prime_components = double(eta_prime_components);
    eta_prime_components(~isfinite(eta_prime_components) | eta_prime_components < 0) = 0;
    if isempty(eta_prime_components)
        eta_l_components = eta_prime_components;
        eta_total = zeros(size(eta_prime_components, 1), size(eta_prime_components, 2));
        return;
    end

    eta_prime_sum = sum(eta_prime_components, 3, "omitnan");
    eta_prime_sum(~isfinite(eta_prime_sum) | eta_prime_sum < 0) = 0;
    eta_total = min(eta_prime_sum, 1);
    eta_l_components = zeros(size(eta_prime_components));
    active = eta_prime_sum > eps;
    partition_scale = zeros(size(eta_prime_sum));
    partition_scale(active) = eta_total(active) ./ eta_prime_sum(active);
    for shock_idx = 1:size(eta_prime_components, 3)
        eta_l = eta_prime_components(:, :, shock_idx) .* partition_scale;
        eta_l(~isfinite(eta_l) | eta_l < 0) = 0;
        eta_l_components(:, :, shock_idx) = eta_l;
    end
end
