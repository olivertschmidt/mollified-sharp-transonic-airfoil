function title_text = podModeTileTitle(mode_label_template, mode_idx, mode_energy)
    mode_label = char(replace(string(mode_label_template), "MODE", string(mode_idx)));
    if numel(mode_energy) >= mode_idx && isfinite(mode_energy(mode_idx))
        title_text = sprintf("%s ($%.2f\\%%$)", ...
            mode_label, 100 * mode_energy(mode_idx));
    else
        title_text = mode_label;
    end
end
