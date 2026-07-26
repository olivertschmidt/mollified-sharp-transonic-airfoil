function [target_gradient, component_deficit_gradients] = cdfTargetGradient(x_seg, dp_seg, eta_seg_components, invalid_seg)
    x_seg = x_seg(:);
    dp_seg = dp_seg(:);
    if isvector(eta_seg_components)
        eta_seg_components = eta_seg_components(:);
    end
    if nargin < 4 || isempty(invalid_seg)
        invalid_seg = false(size(x_seg));
    end
    valid_seg = ~invalid_seg(:);
    if numel(valid_seg) ~= numel(x_seg)
        error("cdfTargetGradient:InvalidMaskSize", ...
            "invalid_seg must have the same number of elements as x_seg.");
    end
    if size(eta_seg_components, 1) ~= numel(x_seg)
        error("cdfTargetGradient:EtaSizeMismatch", ...
            "eta_seg_components must have one row per x_seg point.");
    end
    component_deficit_gradients = zeros(numel(x_seg), size(eta_seg_components, 2));
    smoothing_weight = cdfRawGradientSuppressionWeight(eta_seg_components);
    target_gradient = (1 - smoothing_weight) .* dp_seg;
    for shock_idx = 1:size(eta_seg_components, 2)
        eta_seg = eta_seg_components(:, shock_idx);
        eta_pdf_weight = etaPdfWeight(eta_seg);
        % Normalize over the full integration path.  Masking the airfoil out
        % of this integral can concentrate f_eta in the downstream remnant of
        % a support interval when the upstream part crosses the body.
        eta_mass  = trapezoidIntegral1D(x_seg, eta_pdf_weight);
        delta_p_eta = trapezoidIntegral1D(x_seg, dp_seg .* eta_pdf_weight);
        if ~(isfinite(eta_mass) && eta_mass > eps)
            continue;
        end
        f_eta_seg = eta_pdf_weight / eta_mass;
        target_gradient = target_gradient + delta_p_eta * f_eta_seg;
        component_deficit_gradients(:, shock_idx) = eta_pdf_weight .* dp_seg - ...
            delta_p_eta * f_eta_seg;
    end
end
