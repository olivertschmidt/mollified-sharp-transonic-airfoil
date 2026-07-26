function color = shockSlotColor(base_color, slot_idx, n_slots)
    if n_slots <= 1
        color = base_color;
        return;
    end
    mix = 0.25 * (slot_idx - 1) / max(n_slots - 1, 1);
    color = (1 - mix) * base_color + mix * [1, 1, 1];
    color = min(max(color, 0), 1);
end
