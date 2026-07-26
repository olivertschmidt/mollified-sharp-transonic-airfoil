function [best_result, worst_result] = bestWorstPredictionErrorResult(results, field_name)
    field_name = char(field_name);
    best_result = emptyPredictionErrorResult("testing");
    worst_result = emptyPredictionErrorResult("testing");
    if isempty(results)
        return;
    end

    values = [results.(field_name)];
    valid = isfinite(values);
    if ~any(valid)
        return;
    end

    valid_indices = find(valid);
    [~, best_local_idx] = min(values(valid));
    [~, worst_local_idx] = max(values(valid));
    best_result = results(valid_indices(best_local_idx));
    worst_result = results(valid_indices(worst_local_idx));
end
