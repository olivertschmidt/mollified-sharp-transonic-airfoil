function gpr_model = fitConfiguredGpr(params, response, options)
    response = response(:);
    response_scale = max(std(response), eps(max(abs(response)) + 1));
    fit_args = { ...
        "KernelFunction", "ardsquaredexponential", ...
        "Standardize", true};
    if isfield(options, "fix_hyperparameters") && options.fix_hyperparameters
        fit_args = [fit_args, {"FitMethod", "none"}];
    end

    if ~isempty(options.initial_length_scale)
        fit_args = [fit_args, { ...
            "KernelParameters", [options.initial_length_scale(:); response_scale]}];
    end
    if ~isempty(options.initial_sigma_fraction)
        fit_args = [fit_args, { ...
            "Sigma", max(options.initial_sigma_fraction * response_scale, eps)}];
    end
    if ~isempty(options.sigma_lower_fraction)
        fit_args = [fit_args, { ...
            "SigmaLowerBound", max(options.sigma_lower_fraction * response_scale, eps)}];
    end

    gpr_model = fitrgp(params, response, fit_args{:});
end
