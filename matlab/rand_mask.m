function m = rand_mask(kind)
%RAND_MASK  Random 15-bit error mask with 0, 1, 2 or 3 flipped bits.
    if kind == 0
        m = 0;
    else
        pos = randperm(15, kind) - 1;
        m = sum(2 .^ pos);
    end
end
