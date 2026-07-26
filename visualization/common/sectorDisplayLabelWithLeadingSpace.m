function label = sectorDisplayLabelWithLeadingSpace(model, sector_idx)
    sector_label = sectorDisplayLabel(model, sector_idx);
    sector_body = latexMathBody(sector_label);
    label = "$\; " + sector_body + "$";
end
