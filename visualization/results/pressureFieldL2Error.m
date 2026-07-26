function [l2_relative, l2_absolute, rms_error] = pressureFieldL2Error(model, reference_p, predicted_p)
    valid = isfinite(reference_p) & isfinite(predicted_p) & ~model.inside_airfoil;
    if ~any(valid(:))
        l2_relative = NaN;
        l2_absolute = NaN;
        rms_error = NaN;
        return;
    end

    error_values = predicted_p(valid) - reference_p(valid);
    reference_values = reference_p(valid);
    l2_absolute = sqrt(sum(error_values.^2, "all"));
    reference_l2 = sqrt(sum(reference_values.^2, "all"));
    if isfinite(reference_l2) && reference_l2 > eps
        l2_relative = l2_absolute / reference_l2;
    else
        l2_relative = NaN;
    end
    rms_error = sqrt(mean(error_values.^2, "all"));
end
