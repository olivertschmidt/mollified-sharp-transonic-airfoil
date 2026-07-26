function sector_idx = sourceSectorIndexForAlignedSnapshot(aligned, aligned_snapshot_idx)
    sector_idx = 1;
    if isfield(aligned, "source_sector_index") && ~isempty(aligned.source_sector_index)
        if isscalar(aligned.source_sector_index)
            sector_idx = aligned.source_sector_index;
        elseif numel(aligned.source_sector_index) >= aligned_snapshot_idx
            sector_idx = aligned.source_sector_index(aligned_snapshot_idx);
        end
    end
    sector_idx = round(double(sector_idx));
end
