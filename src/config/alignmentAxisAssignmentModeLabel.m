function label = alignmentAxisAssignmentModeLabel(mode)
    mode = sanitizeAlignmentAxisAssignmentMode(mode);
    switch mode
        case "flow_normal"
            label = "physical tangent/normal assignment using local velocity as cross-shock reference";
        case "pstar_sign"
            label = "physical tangent/normal assignment using signed pressure lobes as cross-shock reference";
        case "geometric"
            label = "single-PCA geometric assignment using physical +x and centerline";
        case "s_reference"
            label = "physical tangent/normal assignment using s_l as tangent reference";
        case "eta_power"
            label = "physical tangent/normal assignment using powered eta_l as tangent reference";
        case "streamwise_normal"
            label = "physical tangent/normal assignment using Cartesian-x as normal reference";
        otherwise
            label = "variance ordering (major_axis=largest PCA variance)";
    end
end
