function s_train = applyTraceByYLineModeToSnapshots( ...
        s_raw_train, grid_size, ~, mode)
    mode = sanitizeSTraceByRowMode(mode);
    s_train = s_raw_train;
    if mode == "none"
        return;
    end
    for i = 1:size(s_raw_train, 1)
        s_i = reshape(double(s_raw_train(i, :)), grid_size);
        s_i = applyTraceByYLineMode(s_i, mode);
        s_train(i, :) = single(s_i(:)');
    end
end
