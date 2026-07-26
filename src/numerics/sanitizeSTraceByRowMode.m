function mode = sanitizeSTraceByRowMode(mode, name)
    if nargin < 2
        name = "s_binary_trace_by_row";
    end
    if islogical(mode) || isnumeric(mode)
        if ~(isscalar(mode) && isfinite(double(mode)))
            error("%s must be false/'none' or true/'binary'.", name);
        end
        if logical(mode)
            mode = "binary";
        else
            mode = "none";
        end
    else
        mode = lower(strtrim(string(mode)));
    end
    if strlength(mode) == 0 || mode == "false" || mode == "off" || ...
            mode == "no" || mode == "thresholded"
        mode = "none";
    elseif mode == "true" || mode == "on" || mode == "yes" || ...
            mode == "binary_trace"
        mode = "binary";
    end
    mode = string(validatestring(char(mode), {'none', 'binary'}));
end
