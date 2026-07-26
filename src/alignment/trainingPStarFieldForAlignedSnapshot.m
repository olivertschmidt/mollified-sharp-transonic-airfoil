function p_star_l_phys = trainingPStarFieldForAlignedSnapshot( ...
        p_star_l_train, train_row, aligned, aligned_snapshot_idx, grid_size)
    if ~ismatrix(p_star_l_train)
        sector_idx = sourceSectorIndexForAlignedSnapshot(aligned, aligned_snapshot_idx);
        if sector_idx < 1 || sector_idx > size(p_star_l_train, 3)
            p_star_l_phys = zeros(grid_size);
            return;
        end
        p_star_l_vec = p_star_l_train(train_row, :, sector_idx);
    else
        p_star_l_vec = p_star_l_train(train_row, :);
    end
    p_star_l_phys = reshape(double(p_star_l_vec), grid_size);
    p_star_l_phys(~isfinite(p_star_l_phys)) = 0;
end
