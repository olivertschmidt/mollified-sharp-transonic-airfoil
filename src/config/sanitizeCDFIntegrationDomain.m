function mode = sanitizeCDFIntegrationDomain(mode)
    mode = lower(strtrim(string(mode)));
    if strlength(mode) == 0
        mode = "local_support";
    end

    if mode == "full_domain"
        mode = "full_domain_left_anchor";
    end
    mode = string(validatestring(char(mode), {'local_support', 'full_domain_left_anchor'}));
end
