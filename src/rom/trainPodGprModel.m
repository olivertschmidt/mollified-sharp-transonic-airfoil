function pod_model = trainPodGprModel( ...
        snapshot_matrix, params, energy_tol, n_modes_max, display_name, gpr_options, ...
        coefficient_snapshot_matrix, coefficient_display_name)
    if nargin < 6 || isempty(gpr_options)
        gpr_options = defaultGprOptions();
    end
    if nargin < 7
        coefficient_snapshot_matrix = [];
    end
    if nargin < 8 || strlength(string(coefficient_display_name)) == 0
        coefficient_display_name = "coefficient snapshots";
    end

    X = double(snapshot_matrix);
    X(~isfinite(X)) = 0;
    params = double(params);
    display_name = string(display_name);
    coefficient_display_name = string(coefficient_display_name);
    use_extended_pod = ~isempty(coefficient_snapshot_matrix);
    if use_extended_pod
        X_coeff = double(coefficient_snapshot_matrix);
        X_coeff(~isfinite(X_coeff)) = 0;
        if size(X_coeff, 1) ~= size(X, 1)
            error("Extended POD coefficient snapshots for %s have %d rows, but field snapshots have %d rows.", ...
                display_name, size(X_coeff, 1), size(X, 1));
        end
    else
        X_coeff = X;
        coefficient_display_name = display_name;
    end

    pod_model = struct();
    pod_model.display_name = display_name;
    pod_model.coefficient_display_name = coefficient_display_name;
    pod_model.pod_coefficient_source = "field";
    if use_extended_pod
        pod_model.pod_coefficient_source = "airfoil_surface_pressure";
    end
    pod_model.mean = mean(X, 1);
    pod_model.basis = zeros(size(X, 2), 0);
    pod_model.source_mean = mean(X_coeff, 1);
    pod_model.source_basis = zeros(size(X_coeff, 2), 0);
    pod_model.gpr_models = {};
    pod_model.constant_coefficients = [];
    pod_model.training_coefficients = [];
    pod_model.training_params = params;
    pod_model.gpr_options = gpr_options;
    pod_model.n_modes = 0;
    pod_model.lambda = [];
    pod_model.energy = [];
    pod_model.reconstruction_errors = [];
    pod_model.source_reconstruction_errors = [];

    Xc = X - pod_model.mean;
    Xc_coeff = X_coeff - pod_model.source_mean;
    if size(X, 1) < 3 || ~any(abs(Xc_coeff(:)) > 0)
        fprintf("%s POD-GPR skipped: no nonconstant snapshot content.\n", display_name);
        return;
    end

    if use_extended_pod
        fprintf("Computing economy SVD for %s snapshots (%d x %d) to extend %s fields (%d columns).\n", ...
            coefficient_display_name, size(X_coeff, 1), size(X_coeff, 2), ...
            display_name, size(X, 2));
    else
        fprintf("Computing economy SVD for %s snapshots (%d x %d).\n", ...
            display_name, size(X, 1), size(X, 2));
    end
    t_svd = tic;
    [~, S_svd, V_r] = svd(Xc_coeff, "econ");
    sigma = diag(S_svd);
    energy = cumsum(sigma.^2) / max(sum(sigma.^2), eps);
    fprintf("%s SVD done in %.1f s.\n", display_name, toc(t_svd));

    n_modes_pod = find(energy >= energy_tol, 1, "first");
    if isempty(n_modes_pod)
        n_modes_pod = numel(sigma);
    end
    n_modes = min([n_modes_pod, n_modes_max, numel(sigma)]);
    source_basis = V_r(:, 1:n_modes);
    C_train = Xc_coeff * source_basis;
    if use_extended_pod
        basis_t = extendedBasisFromCoefficients(C_train, Xc);
        V_r = basis_t';
    else
        V_r = source_basis;
    end

    pod_model.basis = V_r;
    pod_model.source_basis = source_basis;
    pod_model.n_modes = n_modes;
    pod_model.lambda = sigma.^2;
    pod_model.energy = energy;
    pod_model.constant_coefficients = zeros(1, n_modes);
    pod_model.training_coefficients = C_train;
    pod_model.gpr_models = cell(n_modes, 1);

    fprintf("Training up to %d GPR models for %s (retained energy %.6f).\n", ...
        n_modes, display_name, energy(n_modes));
    fprintf("  %s\n", gprOptionsLabel(gpr_options, "POD coefficient GPR"));
    t_gpr = tic;
    n_constant_coefficients = 0;
    for j = 1:n_modes
        coeff_j = C_train(:, j);
        if std(coeff_j) <= 10 * eps(max(abs(coeff_j)) + 1)
            pod_model.constant_coefficients(j) = mean(coeff_j);
            pod_model.gpr_models{j} = [];
            n_constant_coefficients = n_constant_coefficients + 1;
        else
            pod_model.gpr_models{j} = fitConfiguredGpr(params, coeff_j, gpr_options);
            pod_model.constant_coefficients(j) = NaN;
        end
        if mod(j, 5) == 0 || j == n_modes
            fprintf("  %s coefficient %2d / %d (elapsed %.1f s)\n", ...
                display_name, j, n_modes, toc(t_gpr));
        end
    end
    if n_constant_coefficients > 0
        fprintf("  %d %s POD coefficient(s) are constant; their GPR settings are unused.\n", ...
            n_constant_coefficients, display_name);
    end

    X_recon = C_train * V_r' + pod_model.mean;
    pod_model.reconstruction_errors = rowRelativeErrors(X, X_recon);
    if use_extended_pod
        X_coeff_recon = C_train * source_basis' + pod_model.source_mean;
        pod_model.source_reconstruction_errors = rowRelativeErrors(X_coeff, X_coeff_recon);
        fprintf("%s surface-POD relative reconstruction error on %s: mean %.4g, max %.4g.\n", ...
            display_name, coefficient_display_name, ...
            mean(pod_model.source_reconstruction_errors), max(pod_model.source_reconstruction_errors));
        fprintf("%s extended-field relative reconstruction error: mean %.4g, max %.4g.\n", ...
            display_name, mean(pod_model.reconstruction_errors), max(pod_model.reconstruction_errors));
    else
        fprintf("%s POD relative reconstruction error: mean %.4g, max %.4g.\n", ...
            display_name, mean(pod_model.reconstruction_errors), max(pod_model.reconstruction_errors));
    end
end
