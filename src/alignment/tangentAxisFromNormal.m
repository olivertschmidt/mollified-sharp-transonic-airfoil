function e_major = tangentAxisFromNormal(e_minor, sector_def, centroid)
    e_minor = normalizeDirection(e_minor, [1, 0]);
    e_major = [-e_minor(2), e_minor(1)];
    outward_y_sign = shockSectorOutwardYSign(sector_def, centroid(2));
    e_major = orientVectorByYSign(e_major, outward_y_sign);
end
