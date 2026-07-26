function deleteGraphicsHandles(handles)
    if isempty(handles)
        return;
    end
    handles = handles(isgraphics(handles));
    if ~isempty(handles)
        delete(handles);
    end
end
