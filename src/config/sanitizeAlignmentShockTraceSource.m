function mode = sanitizeAlignmentShockTraceSource(mode)
    mode = lower(strtrim(string(mode)));
    if strlength(mode) == 0 || mode == "thresholded" || mode == "thresholded_raw"
        mode = "raw";
    elseif mode == "display" || mode == "eta" || mode == "row_trace" || mode == "s_train"
        mode = "trace";
    end
    mode = string(validatestring(char(mode), {'raw', 'trace'}));
end
