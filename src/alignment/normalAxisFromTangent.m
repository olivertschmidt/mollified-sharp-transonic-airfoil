function e_minor = normalAxisFromTangent(e_major)
    e_minor = [e_major(2), -e_major(1)];
    e_minor = orientVectorByXSign(e_minor, 1);
end
