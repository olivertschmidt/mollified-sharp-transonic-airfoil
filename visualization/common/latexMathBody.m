function body = latexMathBody(label)
    body = string(label);
    if startsWith(body, "$")
        body = extractAfter(body, 1);
    end
    if endsWith(body, "$")
        body = extractBefore(body, strlength(body));
    end
end
