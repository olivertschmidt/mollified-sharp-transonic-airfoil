function slider_step = sliderStepFromResolution(n_steps)
    n_steps = max(1, round(double(n_steps)));
    minor_step = min(1, 1 / n_steps);
    major_step = min(1, 10 / n_steps);
    slider_step = [minor_step, major_step];
end
