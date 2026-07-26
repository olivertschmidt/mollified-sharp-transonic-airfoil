function updatePressureIntegralTableColumnWidths(table_handle, table_data)
    column_names = string(table_handle.ColumnName);
    n_cols = size(table_data, 2);
    widths = cell(1, n_cols);
    for col = 1:n_cols
        n_column_text = size(table_data, 1) + double(col <= numel(column_names));
        column_text = strings(n_column_text, 1);
        row_offset = 0;
        if col <= numel(column_names)
            column_text(1) = column_names(col);
            row_offset = 1;
        end
        column_text(row_offset + (1:size(table_data, 1))) = string(table_data(:, col));
        max_chars = max(strlength(column_text), [], "all", "omitnan");
        widths{col} = max(34, 7 * double(max_chars) + 12);
    end
    table_handle.ColumnWidth = widths;
end
