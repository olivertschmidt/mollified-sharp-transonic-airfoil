function deleteCurrentPredictionGraphics(ax)
    deleteTaggedGraphics(ax, "current_prediction_surface");
    deleteTaggedGraphics(ax, "eta_l_contour");
    deleteTaggedGraphics(ax, "eta_power_pca_contour");
    deleteTaggedGraphics(ax, "shock_geometry_annotation");
    deleteTaggedGraphics(ax, "principal_axis_annotation");
    deleteTaggedGraphics(ax, "pstar_geometry_annotation");
    deleteTaggedGraphics(ax, "angle_of_attack_arrow");
    deleteTaggedGraphics(ax, "eta_annotation_legend");
end
