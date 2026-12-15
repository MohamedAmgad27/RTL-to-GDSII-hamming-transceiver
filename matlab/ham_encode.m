function cw = ham_encode(d)
%HAM_ENCODE  Systematic codeword  {DATA[10:0], P(3), P(2), P(1), P(0)}.
%   d  : N-by-11 bits (MSB first)      cw : N-by-15 bits (column 1 = bit 14 ... column 15 = bit 0)
    cw = [d, ham_parity(d)];
end
