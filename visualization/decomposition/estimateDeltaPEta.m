function delta_p_eta = estimateDeltaPEta(p, eta, dx, dy)
    [~, dp_dx] = gradient(p, dy, dx);
    eta(~isfinite(eta) | eta < 0) = 0;
    column_mass = sum(eta, 1, "omitnan") * dx;
    delta_p_eta_per_column = sum(dp_dx, 1, "omitnan") * dx;
    valid_columns = column_mass > 1e-12 & isfinite(delta_p_eta_per_column);

    if any(valid_columns)
        weights = column_mass(valid_columns);
        delta_p_eta = sum(delta_p_eta_per_column(valid_columns) .* weights, "omitnan") / ...
            sum(weights, "omitnan");
    else
        finite_values = p(isfinite(p));
        if isempty(finite_values)
            delta_p_eta = NaN;
        else
            delta_p_eta = max(finite_values, [], "all") - min(finite_values, [], "all");
        end
    end
end
