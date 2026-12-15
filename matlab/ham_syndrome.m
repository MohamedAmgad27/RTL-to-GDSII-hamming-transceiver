function s = ham_syndrome(cw)
%HAM_SYNDROME  RX check: recompute parity from DATA[10:0], XOR with received PARITY[3:0].
%   cw : N-by-15 received bits (MSB first)       s : N-by-4 syndrome S[3:0]
%   word_err = any(s, 2)   (non-zero syndrome = error detected)
    s = mod(ham_parity(cw(:, 1:11)) + cw(:, 12:15), 2);
end
