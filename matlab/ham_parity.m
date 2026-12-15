function p = ham_parity(d)
%HAM_PARITY  Project Hamming (15,11) parity generator, straight from the spec.
%   d : N-by-11 bit matrix, MSB first  -> column 1 = D(10) ... column 11 = D(0)
%   p : N-by-4  bit matrix             -> column 1 = P(3) ... column 4  = P(0)
%
%   P(3) = D0 ^ D1 ^ D2 ^ D4 ^ D6 ^ D7 ^ D10
%   P(2) = D2 ^ D3 ^ D4 ^ D5 ^ D7 ^ D9 ^ D10
%   P(1) = D1 ^ D2 ^ D3 ^ D4 ^ D6 ^ D8 ^ D9
%   P(0) = D0 ^ D1 ^ D2 ^ D3 ^ D5 ^ D7 ^ D8
    D  = fliplr(d);                       % D(:,k+1) = D(k)
    P3 = mod(sum(D(:, [0 1 2 4 6 7 10] + 1), 2), 2);
    P2 = mod(sum(D(:, [2 3 4 5 7 9 10] + 1), 2), 2);
    P1 = mod(sum(D(:, [1 2 3 4 6 8 9] + 1), 2), 2);
    P0 = mod(sum(D(:, [0 1 2 3 5 7 8] + 1), 2), 2);
    p  = [P3 P2 P1 P0];
end
