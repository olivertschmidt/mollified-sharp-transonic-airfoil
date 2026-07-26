function side_mask = bridgeSourceSideMask(y_values, sector_name)
    if sector_name == "upper_airfoil"
        side_mask = y_values >= 0;
    else
        side_mask = y_values <= 0;
    end
end
