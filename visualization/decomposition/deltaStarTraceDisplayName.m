function display_name = deltaStarTraceDisplayName(model, sector_idx)
    sector_body = latexMathBody(sectorDisplayLabel(model, sector_idx));
    display_name = "$\delta^\star_{" + sector_body + "}$";
end
