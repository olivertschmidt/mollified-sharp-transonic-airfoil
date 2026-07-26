function sendGraphicsToBack(handle)
    if isempty(handle) || ~isgraphics(handle)
        return;
    end

    try
        uistack(handle, "bottom");
    catch
        % Draw-order adjustment is optional.
    end
end
