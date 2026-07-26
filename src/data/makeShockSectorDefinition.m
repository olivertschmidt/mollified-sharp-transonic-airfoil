function sector_def = makeShockSectorDefinition(name, display_name, mask, color)
    sector_def = emptyShockSectorDefinition();
    sector_def.name = string(name);
    sector_def.base_name = string(name);
    sector_def.display_name = string(display_name);
    sector_def.base_display_name = string(display_name);
    sector_def.mask = mask;
    sector_def.color = color;
end
