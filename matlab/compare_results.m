function ok = compare_results(expfile, rtlfile)
%COMPARE_RESULTS  Automated MATLAB-vs-RTL comparison (bonus item).
%   ok = compare_results('matlab_vectors.txt', 'rtl_results.txt')
%   rtl_results.txt is written by tb_transceiver_top.v in the same format as
%   matlab_vectors.txt, so every line must be identical.
    if nargin < 1, expfile = 'matlab_vectors.txt'; end
    if nargin < 2, rtlfile = 'rtl_results.txt';    end
    a = read_lines(expfile);
    b = read_lines(rtlfile);
    fprintf('MATLAB vectors : %d lines (%s)\n', numel(a), expfile);
    fprintf('RTL results    : %d lines (%s)\n', numel(b), rtlfile);
    n   = min(numel(a), numel(b));
    bad = 0;
    for k = 1:n
        if ~strcmp(a{k}, b{k})
            bad = bad + 1;
            if bad <= 10
                fprintf('  MISMATCH line %d\n    matlab: %s\n    rtl   : %s\n', k, a{k}, b{k});
            end
        end
    end
    ok = (bad == 0) && (numel(a) == numel(b)) && n > 0;
    if ok
        fprintf('PASS: all %d vectors match\n', n);
    else
        fprintf('FAIL: %d mismatching lines, line-count difference = %d\n', bad, numel(a) - numel(b));
    end
end

function c = read_lines(f)
    txt = fileread(f);
    txt = strrep(txt, char(13), '');
    c   = strsplit(txt, char(10));
    c   = c(~cellfun(@isempty, strtrim(c)));
    c   = cellfun(@strtrim, c, 'UniformOutput', false);
end
