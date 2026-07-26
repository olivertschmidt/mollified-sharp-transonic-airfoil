function scores = predictShockPresenceScores(presence_model, query_params)
    if isempty(presence_model.gpr_model)
        scores = repmat(presence_model.constant_score, size(query_params, 1), 1);
    else
        scores = predict(presence_model.gpr_model, query_params);
    end
    scores = min(max(scores, 0), 1);
end
