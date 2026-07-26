function pixel_idx_list = connectedComponentPixelIdxList(active_mask)
    if exist("bwconncomp", "file") == 2
        cc = bwconncomp(active_mask, 8);
        pixel_idx_list = cc.PixelIdxList;
        return;
    end

    active_mask = logical(active_mask);
    labels = zeros(size(active_mask));
    active_idx = find(active_mask);
    pixel_idx_list = {};
    n_rows = size(active_mask, 1);
    n_cols = size(active_mask, 2);
    queue = zeros(numel(active_idx), 1);

    for seed = active_idx(:)'
        if labels(seed) ~= 0
            continue;
        end

        component_id = numel(pixel_idx_list) + 1;
        head = 1;
        tail = 1;
        queue(tail) = seed;
        labels(seed) = component_id;
        component_pixels = zeros(numel(active_idx), 1);
        n_component_pixels = 0;

        while head <= tail
            current = queue(head);
            head = head + 1;
            n_component_pixels = n_component_pixels + 1;
            component_pixels(n_component_pixels) = current;
            [row, col] = ind2sub(size(active_mask), current);

            row_min = max(row - 1, 1);
            row_max = min(row + 1, n_rows);
            col_min = max(col - 1, 1);
            col_max = min(col + 1, n_cols);
            for rr = row_min:row_max
                for cc = col_min:col_max
                    if rr == row && cc == col
                        continue;
                    end
                    neighbor = sub2ind(size(active_mask), rr, cc);
                    if active_mask(neighbor) && labels(neighbor) == 0
                        tail = tail + 1;
                        queue(tail) = neighbor;
                        labels(neighbor) = component_id;
                    end
                end
            end
        end

        pixel_idx_list{component_id} = component_pixels(1:n_component_pixels); %#ok<AGROW>
    end
end
