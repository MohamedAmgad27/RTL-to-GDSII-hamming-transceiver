function [ev, ee, ed] = golden_packet(d, hm, pm)
%GOLDEN_PACKET  Expected top-level result of one packet through TX -> error mask -> RX.
%   d  : 11-bit payload (integer)
%   hm : 15-bit error mask XORed onto the header word
%   pm : 15-bit error mask XORed onto the payload word
%   ev, ee : expected number of rx_valid / rx_error pulses
%   ed     : expected rx_data (0 when ev == 0)
    HDR = ham_header();
    pay = bits2int(ham_encode(int2bits(d, 11)));
    w0  = bitxor(HDR, hm);
    w1  = bitxor(pay, pm);
    [ev, ee, ld] = rx_model([w0 w1 0 0 0]);          % frame followed by idle
    ed = 0;
    if ev > 0, ed = ld; end
end
