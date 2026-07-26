function [x_plus, x_minus] = pstarLobeCentroidsFromTransformDescriptor(descriptor_names, values)
    descriptor_names = string(descriptor_names);
    plus_x_idx = find(descriptor_names == "pstar_plus_centroid_x", 1);
    plus_y_idx = find(descriptor_names == "pstar_plus_centroid_y", 1);
    minus_x_idx = find(descriptor_names == "pstar_minus_centroid_x", 1);
    minus_y_idx = find(descriptor_names == "pstar_minus_centroid_y", 1);
    if ~isempty(plus_x_idx) && ~isempty(plus_y_idx) && ...
            ~isempty(minus_x_idx) && ~isempty(minus_y_idx)
        x_plus = [values(plus_x_idx), values(plus_y_idx)];
        x_minus = [values(minus_x_idx), values(minus_y_idx)];
    else
        x_plus = [NaN, NaN];
        x_minus = [NaN, NaN];
    end
end
