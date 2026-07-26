function updatePressureIntegralTable(table_handle, reference, ref_metrics, pred_metrics)
    if isempty(table_handle) || ~isgraphics(table_handle)
        return;
    end
    table_data = pressureIntegralTableData(reference, ref_metrics, pred_metrics);
    table_handle.Data = table_data;
    updatePressureIntegralTableColumnWidths(table_handle, table_data);
end
