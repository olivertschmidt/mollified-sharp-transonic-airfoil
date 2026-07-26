function handle = addShockGeometryLegend(ax, handles)
    if nargin < 2
        handles = findobj(ax, "-regexp", "Tag", ...
            "^(shock_geometry_annotation|principal_axis_annotation)$");
    end
    handles = handles(isgraphics(handles));
    if isempty(handles)
        handle = gobjects(0);
        return;
    end
    display_names = string(get(handles, "DisplayName"));
    if isscalar(display_names)
        display_names = string({display_names});
    end
    keep = strlength(display_names) > 0;
    handles = handles(keep);
    if isempty(handles)
        handle = gobjects(0);
        return;
    end
    handle = legend(ax, handles, ...
        "Location", "south", ...
        "Interpreter", "latex", ...
        "FontSize", 7, ...
        "Box", "on");
end
