function handle = plotPhysicalPrincipalAxis(ax, center, direction, length_value, line_color, line_style, display_name)
    handle = gobjects(0);
    if ~all(isfinite(center)) || ~all(isfinite(direction)) || ~(isfinite(length_value) && length_value > 0)
        return;
    end
    if nargin < 6 || strlength(string(line_style)) == 0
        line_style = "-";
    end
    if nargin < 7
        display_name = "";
    end

    direction = direction(:)' / norm(direction);
    endpoint = center + length_value * direction;
    handle = plotFilledArrow(ax, center, endpoint, line_color, line_style, 1.1, ...
        display_name, "principal_axis_annotation", "on");
end
