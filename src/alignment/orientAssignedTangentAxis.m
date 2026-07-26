function e_major = orientAssignedTangentAxis(e_major, sector_def, centroid)
    e_major = normalizeDirection(e_major, [0, 1]);
    outward_y_sign = shockSectorOutwardYSign(sector_def, centroid(2));
    e_major = orientVectorByYSign(e_major, outward_y_sign);
end
