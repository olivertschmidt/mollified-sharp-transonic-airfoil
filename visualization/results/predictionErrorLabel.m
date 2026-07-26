function label = predictionErrorLabel(model, p_error, reference)
    valid = isfinite(p_error) & ~model.inside_airfoil;
    if any(valid(:))
        error_values = p_error(valid);
        rms_error = sqrt(mean(error_values.^2, "all"));
        max_abs_error = max(abs(error_values), [], "all");
    else
        rms_error = NaN;
        max_abs_error = NaN;
    end

    label = sprintf("%s sample %d\nRMS $=%.4g$\nmax $|e|=%.4g$", ...
        char(reference.dataset), reference.sample_id, rms_error, max_abs_error);
end

% CDF-integral construction of the mollified pressure p_tilde and the
% pressure correction p_star, the code variable for p^\star = p - p_tilde.
%
% For each detected shock n and x-column j, first build the pre-partition
% smoothed component indicator eta'_n, then partition it into eta_n fields
% that add to the total smoothing field eta:
%   eta_n = eta'_n * min(1, 1 / sum_m eta'_m).
% The modified gradient is then:
%   dp_tilde_dx(:,j) = (1-sum_n eta_nj) .* dp_dx(:,j)
%                      + sum_n Delta_p_nj * f_nj
% with f_n = eta_n / integral(eta_n dx) and
% Delta_p_nj = integral(dp_dx(:,j) .* eta_nj dx). This also produces additive
% component corrections p_star_n whose sum is the training p_star field.
% In "local_support" mode p_tilde is set equal to p outside the eta-informed
% local supports and at x_-/x_+. In "full_domain_left_anchor" mode each
% active x-column is integrated over the whole domain from the left boundary.
