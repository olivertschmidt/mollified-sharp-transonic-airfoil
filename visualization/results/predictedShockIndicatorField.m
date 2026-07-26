function s_field = predictedShockIndicatorField(model, ~, predicted_p)
    s_field = pressureGradientShockIndicator(predicted_p, model);
    s_field = normalizedIndicatorField(s_field, model.inside_airfoil);
end
