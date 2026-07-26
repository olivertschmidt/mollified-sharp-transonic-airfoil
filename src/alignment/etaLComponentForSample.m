function eta_l = etaLComponentForSample( ...
        eta_l_train, sample_idx, Xq, sample_region_mask, sector_def)
    eta_l = zeros(size(Xq));
    if isempty(eta_l_train) || sample_idx > size(eta_l_train, 1)
        return;
    end

    uses_component_eta = ~ismatrix(eta_l_train);
    if uses_component_eta
        sector_idx = sectorIndexFromDefinition(sector_def);
        if sector_idx < 1 || sector_idx > size(eta_l_train, 3)
            return;
        end
        eta_l = reshape( ...
            double(eta_l_train(sample_idx, :, sector_idx)), size(Xq));
        eta_l(~isfinite(eta_l)) = 0;
    else
        eta_l = reshape(double(eta_l_train(sample_idx, :)), size(Xq));
        eta_l(~sample_region_mask | ~isfinite(eta_l)) = 0;
    end
    eta_l(eta_l < 0) = 0;
end
