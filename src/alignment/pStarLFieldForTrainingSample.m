function p_star_l = pStarLFieldForTrainingSample( ...
        p_star_l_train, sample_idx, Xq, sample_region_mask, sector_def)
    p_star_l = [];
    if isempty(p_star_l_train) || sample_idx < 1 || sample_idx > size(p_star_l_train, 1)
        return;
    end
    if ~ismatrix(p_star_l_train)
        sector_idx = sectorIndexFromDefinition(sector_def);
        if sector_idx < 1 || sector_idx > size(p_star_l_train, 3)
            return;
        end
        p_star_l = reshape(double(p_star_l_train(sample_idx, :, sector_idx)), size(Xq));
    else
        p_star_l = reshape(double(p_star_l_train(sample_idx, :)), size(Xq));
    end
    p_star_l(~sample_region_mask | ~isfinite(p_star_l)) = 0;
end
