function s_trace = binaryCenterOfMassTraceByYLine(s)
    s = double(s);
    s(~isfinite(s) | s < 0) = 0;
    s_trace = zeros(size(s));
    x_indices = (1:size(s, 1))';
    for j = 1:size(s, 2)
        column_values = s(:, j);
        positive = column_values > 0;
        row_mass = sum(column_values(positive), "omitnan");
        if isfinite(row_mass) && row_mass > 0
            center_idx = sum(x_indices(positive) .* column_values(positive), "omitnan") / row_mass;
            active_indices = find(positive);
            [~, nearest_local_idx] = min(abs(active_indices - center_idx));
            s_trace(active_indices(nearest_local_idx), j) = 1;
        end
    end
end
