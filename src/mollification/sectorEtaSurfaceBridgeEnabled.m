function enabled = sectorEtaSurfaceBridgeEnabled(sector_def)
    enabled = isfield(sector_def, "eta_surface_bridge") && ...
        isscalar(sector_def.eta_surface_bridge) && logical(sector_def.eta_surface_bridge);
end
