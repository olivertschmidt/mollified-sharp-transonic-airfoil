function display_name = transformDescriptorDisplayName(descriptor_name, model, sector_idx)
    sector_label = sectorDisplayLabel(model, sector_idx);
    sector_body = latexMathBody(sector_label);
    descriptor_name = string(descriptor_name);
    switch descriptor_name
        case "omega"
            display_name = "$\Omega_{" + sector_body + "}$";
        otherwise
            display_name = "$\mathrm{" + descriptor_name + "}\," + sector_body + "$";
    end
end
