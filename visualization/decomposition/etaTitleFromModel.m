function title_text = etaTitleFromModel(model)
    switch etaNormalizationFromModel(model)
        case "none"
            title_text = "$\eta=s_\sigma$";
        case "global_peak"
            title_text = "$\eta=s_\sigma/\max s_\sigma$";
        case "wall_peak"
            title_text = "$\eta=s_\sigma/\max_x s_\sigma(x,y_{\mathrm{wall}})$";
        case "binary_global_peak"
            title_text = "$\eta=\mathcal{G}_\sigma[\mathbf{1}_{s>0}]/\max \mathcal{G}_\sigma[\mathbf{1}_{s>0}]$";
        case "binary_line_peak"
            title_text = "$\eta=\mathcal{G}_\sigma[\mathbf{1}_{s>0}]/\mathcal{G}_\sigma[\mathrm{unit\,line}]$";
        case "guarded_row_peak"
            title_text = "$\eta=\mathrm{guarded}\;s_\sigma/\max_x s_\sigma$";
        case "row_peak"
            title_text = "$\eta=s_\sigma/\max_x s_\sigma$";
        otherwise
            title_text = "$\eta$";
    end
end
