function deleteTaggedGraphics(ax, tag)
    if isempty(ax) || ~isgraphics(ax)
        return;
    end
    deleteGraphicsHandles(findall(ax, "Tag", tag));
end
