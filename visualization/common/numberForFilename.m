function txt = numberForFilename(value)
    txt = sprintf("%+.6f", value);
    txt = strrep(txt, '+', 'p');
    txt = strrep(txt, '-', 'm');
    txt = strrep(txt, '.', 'p');
end
