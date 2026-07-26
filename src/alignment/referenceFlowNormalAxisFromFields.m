function [flow_normal_ref, has_reference, reference_source] = referenceFlowNormalAxisFromFields( ...
        flow_ux, flow_uy, eta_l, s_indicator, Xq, Yq, centroid)
    flow_normal_ref = [NaN, NaN];
    has_reference = false;
    reference_source = "none";
    if isempty(flow_ux) || isempty(flow_uy) || ...
            ~isequal(size(flow_ux), size(Xq)) || ~isequal(size(flow_uy), size(Xq))
        return;
    end

    ux = double(flow_ux);
    uy = double(flow_uy);
    valid_flow = isfinite(ux) & isfinite(uy) & hypot(ux, uy) > eps;
    eta_l = double(eta_l);
    s_indicator = double(s_indicator);
    eta_l(~isfinite(eta_l) | eta_l < 0) = 0;
    s_indicator(~isfinite(s_indicator) | s_indicator < 0) = 0;

    % Primary flow reference: the flow direction averaged on the actual shock
    % score inside the eta support. This avoids letting surface-bridge eta mass
    % dominate the direction when s is zero there.
    weights = eta_l .* s_indicator;
    weights(~valid_flow) = 0;
    [flow_normal_ref, has_reference] = weightedFlowDirection(ux, uy, weights);
    if has_reference
        reference_source = "eta_s_weighted_flow";
        return;
    end

    % Fallback: eta-weighted flow average. This handles cases where the product
    % support is empty or the product-weighted vector cancels.
    weights = eta_l;
    weights(~valid_flow) = 0;
    [flow_normal_ref, has_reference] = weightedFlowDirection(ux, uy, weights);
    if has_reference
        reference_source = "eta_weighted_flow";
        return;
    end

    % Last fallback: nearest local flow vector at the eta centroid. This is used
    % only if the weighted averages cancel or have no valid support.
    if nargin >= 7 && all(isfinite(centroid))
        x_nodes = Xq(:, 1);
        y_nodes = Yq(1, :)';
        [~, ix] = min(abs(x_nodes - centroid(1)));
        [~, iy] = min(abs(y_nodes - centroid(2)));
        u_centroid = [ux(ix, iy), uy(ix, iy)];
        if valid_flow(ix, iy) && all(isfinite(u_centroid)) && norm(u_centroid) > eps
            flow_normal_ref = u_centroid / norm(u_centroid);
            has_reference = true;
            reference_source = "centroid_nearest_flow";
        end
    end
end
