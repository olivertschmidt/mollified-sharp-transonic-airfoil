function mode = alignmentAxisAssignmentModeFromModel(model)
    mode = "flow_normal";
    if isstruct(model) && isfield(model, "alignment_axis_assignment_mode")
        mode = model.alignment_axis_assignment_mode;
    end
    mode = sanitizeAlignmentAxisAssignmentMode(mode);
end
