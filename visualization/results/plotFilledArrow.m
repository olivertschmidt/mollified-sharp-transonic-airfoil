function shaft_handle = plotFilledArrow(ax, start_point, end_point, line_color, line_style, line_width, display_name, tag, handle_visibility)
    shaft_handle = gobjects(0);
    if nargin < 5 || strlength(string(line_style)) == 0
        line_style = "-";
    end
    if nargin < 6 || isempty(line_width)
        line_width = 1.1;
    end
    if nargin < 7
        display_name = "";
    end
    if nargin < 8
        tag = "";
    end
    if nargin < 9
        handle_visibility = "on";
    end
    start_point = double(start_point(:)');
    end_point = double(end_point(:)');
    if numel(start_point) < 2 || numel(end_point) < 2 || ...
            ~all(isfinite([start_point(1:2), end_point(1:2)]))
        return;
    end
    direction = end_point(1:2) - start_point(1:2);
    arrow_length = norm(direction);
    if ~(isfinite(arrow_length) && arrow_length > 0)
        return;
    end
    direction = direction / arrow_length;
    shaft_handle = plot(ax, [start_point(1), end_point(1)], [start_point(2), end_point(2)], ...
        "Color", line_color, ...
        "LineStyle", line_style, ...
        "LineWidth", line_width, ...
        "DisplayName", display_name, ...
        "HandleVisibility", handle_visibility, ...
        "Tag", tag);

    axis_span = max([diff(xlim(ax)), diff(ylim(ax)), eps]);
    head_len = min(0.025 * axis_span, 0.35 * arrow_length);
    head_width = 0.55 * head_len;
    normal = [-direction(2), direction(1)];
    head_base = end_point(1:2) - head_len * direction;
    x_head = [end_point(1), ...
        head_base(1) + head_width * normal(1), ...
        head_base(1) - head_width * normal(1)];
    y_head = [end_point(2), ...
        head_base(2) + head_width * normal(2), ...
        head_base(2) - head_width * normal(2)];
    patch(ax, x_head, y_head, line_color, ...
        "EdgeColor", line_color, ...
        "LineWidth", line_width, ...
        "HandleVisibility", "off", ...
        "Tag", tag);
end
