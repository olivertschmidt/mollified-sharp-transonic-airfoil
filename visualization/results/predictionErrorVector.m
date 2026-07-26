function values = predictionErrorVector(results, field_name)
    if isempty(results)
        values = [];
        return;
    end
    values = [results.(char(field_name))];
end
