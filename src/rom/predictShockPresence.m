function [has_shock, shock_score] = predictShockPresence(presence_model, alpha, mach)
    if isempty(presence_model.gpr_model)
        shock_score = presence_model.constant_score;
    else
        shock_score = predict(presence_model.gpr_model, [alpha, mach]);
    end
    shock_score = min(max(shock_score, 0), 1);
    has_shock = shock_score >= presence_model.threshold;
end
