function sector_defs = applyEtaSurfaceBridgeFlags(sector_defs, flags)
    flags = sanitizeLogicalSectorFlags(flags, numel(sector_defs), "eta_surface_bridge_by_sector");
    for sector_idx = 1:numel(sector_defs)
        sector_defs(sector_idx).eta_surface_bridge = flags(sector_idx);
    end
end
