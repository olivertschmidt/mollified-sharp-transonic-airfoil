function handles = plotAngleOfAttackArrow(ax, alpha_deg)
    deleteTaggedGraphics(ax, "angle_of_attack_arrow");
    handles = gobjects(0);
    if nargin < 2 || ~(isscalar(alpha_deg) && isfinite(alpha_deg))
        return;
    end

    x_tail = -0.45;
    x_tip = -0.08;
    y_tip = 0;
    y_tail = y_tip - (x_tip - x_tail) * tand(alpha_deg);
    handles = plotFilledArrow(ax, [x_tail, y_tail], [x_tip, y_tip], ...
        "k", "-", 1.1, "", "angle_of_attack_arrow", "off");
end
