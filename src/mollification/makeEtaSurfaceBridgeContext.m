function context = makeEtaSurfaceBridgeContext(sector_defs, Yq)
    context = struct( ...
        "sector_defs", [], ...
        "y_values", []);
    if nargin < 1 || isempty(sector_defs)
        return;
    end
    if nargin < 2 || isempty(Yq)
        return;
    end

    context.sector_defs = sector_defs;
    context.y_values = Yq(1, :);
end
