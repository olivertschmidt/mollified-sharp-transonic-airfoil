function label = gprOptionsLabel(options, prefix)
    if isempty(options.initial_length_scale)
        length_text = "fitrgp default length-scale initialization";
    else
        length_text = sprintf("length-scale init/fixed [alpha %.4g, Mach %.4g]", ...
            options.initial_length_scale(1), options.initial_length_scale(2));
    end
    if isempty(options.initial_sigma_fraction)
        sigma_text = "fitrgp default Sigma initialization";
    else
        sigma_text = sprintf("Sigma init %.4g*std(y)", options.initial_sigma_fraction);
    end
    if isfield(options, "fix_hyperparameters") && options.fix_hyperparameters
        lower_text = "Sigma lower bound inactive";
    elseif isempty(options.sigma_lower_fraction)
        lower_text = "fitrgp default Sigma lower bound";
    else
        lower_text = sprintf("Sigma lower %.4g*std(y)", options.sigma_lower_fraction);
    end
    if isfield(options, "fix_hyperparameters") && options.fix_hyperparameters
        mode_text = "fixed hyperparameters";
    else
        mode_text = "optimized from initial values";
    end
    label = sprintf("%s: %s; %s; %s; %s.", ...
        prefix, mode_text, length_text, sigma_text, lower_text);
end
