function sector_defs = expandShockSectorDefinitions(base_sector_defs, max_shocks_per_sector)
    max_shocks_per_sector = sanitizeMaxShocksPerSector( ...
        max_shocks_per_sector, numel(base_sector_defs));
    n_slots_total = sum(max_shocks_per_sector);
    if n_slots_total < 1
        error("At least one shock slot must be enabled across all sectors.");
    end

    sector_defs = repmat(emptyShockSectorDefinition(), 1, n_slots_total);
    count = 0;
    fprintf("Shock slots by sector:\n");
    for base_idx = 1:numel(base_sector_defs)
        n_slots = max_shocks_per_sector(base_idx);
        fprintf("  %-18s: %d\n", base_sector_defs(base_idx).display_name, n_slots);
        for slot_idx = 1:n_slots
            count = count + 1;
            sector_defs(count) = base_sector_defs(base_idx);
            sector_defs(count).base_name = base_sector_defs(base_idx).name;
            sector_defs(count).base_display_name = base_sector_defs(base_idx).display_name;
            sector_defs(count).shock_slot = slot_idx;
            sector_defs(count).shock_slot_count = n_slots;
            if n_slots > 1
                sector_defs(count).name = string(sprintf("%s_%d", ...
                    char(base_sector_defs(base_idx).name), slot_idx));
                sector_defs(count).display_name = string(sprintf("%s #%d", ...
                    char(base_sector_defs(base_idx).display_name), slot_idx));
                sector_defs(count).color = shockSlotColor( ...
                    base_sector_defs(base_idx).color, slot_idx, n_slots);
            end
        end
    end
    fprintf("\n");
end
