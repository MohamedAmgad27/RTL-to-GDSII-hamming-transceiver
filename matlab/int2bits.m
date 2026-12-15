function b = int2bits(x, n)
%INT2BITS  Integers to bit matrix, MSB first (base MATLAB only, no toolbox).
%   b = int2bits(x, n)   x : N-by-1 (or scalar) non-negative integers
%                        b : N-by-n matrix, b(:,1) = MSB ... b(:,n) = LSB
    x = x(:);
    b = zeros(numel(x), n);
    for k = 1:n
        b(:, k) = bitget(x, n - k + 1);
    end
end
