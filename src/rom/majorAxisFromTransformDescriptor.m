function major_axis = majorAxisFromTransformDescriptor(descriptor_names, values)
    descriptor_names = string(descriptor_names);
    cos2_idx = find(descriptor_names == "major_axis_cos2theta", 1);
    sin2_idx = find(descriptor_names == "major_axis_sin2theta", 1);
    if ~isempty(cos2_idx) && ~isempty(sin2_idx)
        cos2theta = values(cos2_idx);
        sin2theta = values(sin2_idx);
        if all(isfinite([cos2theta, sin2theta])) && hypot(cos2theta, sin2theta) > eps
            theta = 0.5 * atan2(sin2theta, cos2theta);
            major_axis = [cos(theta), sin(theta)];
            return;
        end
    end

    % Backward-compatible fallback for transform models built before the
    % doubled-angle descriptor was introduced.
    x_idx = find(descriptor_names == "major_axis_x", 1);
    y_idx = find(descriptor_names == "major_axis_y", 1);
    if ~isempty(x_idx) && ~isempty(y_idx)
        major_axis = [values(x_idx), values(y_idx)];
    else
        major_axis = [0, 1];
    end
end
