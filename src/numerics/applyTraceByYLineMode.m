function s_trace = applyTraceByYLineMode(s, mode)
    mode = sanitizeSTraceByRowMode(mode);
    switch mode
        case "none"
            s_trace = s;
            s_trace(~isfinite(s_trace) | s_trace < 0) = 0;
        case "binary"
            s_trace = binaryCenterOfMassTraceByYLine(s);
    end
end
