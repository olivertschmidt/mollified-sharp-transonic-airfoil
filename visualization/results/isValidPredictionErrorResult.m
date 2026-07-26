function is_valid = isValidPredictionErrorResult(result)
    is_valid = isstruct(result) && isfield(result, "index") && ...
        isscalar(result.index) && isfinite(result.index) && result.index >= 1;
end
