function color = sectorDisplayColor(model, sector_idx)
    color = fallbackSectorColor(sector_idx);
    if isempty(model) || ~(isscalar(sector_idx) && isfinite(sector_idx))
        return;
    end
    sector_idx = round(sector_idx);
    if isfield(model, "sector_models") && sector_idx >= 1 && ...
            sector_idx <= numel(model.sector_models)
        sector_model = model.sector_models{sector_idx};
        if isstruct(sector_model) && isfield(sector_model, "color") && ...
                numel(sector_model.color) == 3 && all(isfinite(sector_model.color))
            color = double(sector_model.color(:)');
            return;
        end
    end
end
