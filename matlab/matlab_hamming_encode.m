function [cw, used] = matlab_hamming_encode(msg)
%MATLAB_HAMMING_ENCODE  MATLAB's built-in Hamming (15,11) encoder.
%   msg : N-by-11 bits       cw : N-by-15 = [parity(4) | message(11)]  (MATLAB layout)
%   Uses encode(msg,15,11,'hamming/binary'); falls back to mod(msg*G,2) with
%   G from hammgen(4) (which is what encode computes) if encode is unavailable.
    N = size(msg, 1);
    try
        c = encode(msg, 15, 11, 'hamming/binary');
        if ~(size(c, 1) == N && size(c, 2) == 15)
            c = reshape(c(:), 15, N).';
        end
        cw = c;  used = 'encode(msg,15,11,''hamming/binary'')';
    catch
        [~, g] = hammgen(4);
        cw = mod(msg * g, 2);
        used = 'mod(msg*G,2) with G from hammgen(4)';
    end
end
