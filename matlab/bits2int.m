function x = bits2int(b)
%BITS2INT  Bit matrix (MSB first) to integers.   x = bits2int(b), b is N-by-n.
    n = size(b, 2);
    x = b * (2 .^ (n-1:-1:0))';
end
