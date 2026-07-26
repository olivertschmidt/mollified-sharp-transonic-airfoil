function label = referenceSampleTableLabel(reference)
    if strlength(string(reference.dataset)) == 0 || ~isfinite(reference.sample_id)
        label = "Airfoil surface Cp integrals";
    else
        label = sprintf("%s reference", char(reference.dataset));
    end
end
