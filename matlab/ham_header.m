function h = ham_header()
%HAM_HEADER  Header codeword as an integer: {11'h7EB, parity(11'h7EB)} (= 15'h7EBE).
    h = bits2int(ham_encode(int2bits(hex2dec('7EB'), 11)));
end
