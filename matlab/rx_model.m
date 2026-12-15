function [nv, ne, last_data] = rx_model(words)
%RX_MODEL  Word-by-word golden model of the RX FSM (matches the RTL / FSM diagram).
%   words     : vector of 15-bit received words, one per clock cycle
%   nv, ne    : number of rx_valid / rx_error pulses produced
%   last_data : rx_data of the last valid payload
%
%   RX_IDLE    : word == HDR  -> RX_PAYLOAD
%                word == 0    -> stay
%                otherwise    -> RX_SKIP, rx_error pulse (bad header)
%   RX_PAYLOAD : always -> RX_IDLE; syndrome==0 -> rx_valid, else rx_error
%   RX_SKIP    : discard one word, always -> RX_IDLE
    HDR = ham_header();
    state = 0;  nv = 0;  ne = 0;  last_data = 0;
    for k = 1:numel(words)
        w = words(k);
        switch state
            case 0                                   % RX_IDLE
                if w == HDR
                    state = 1;
                elseif w ~= 0
                    state = 2;
                    ne = ne + 1;
                end
            case 1                                   % RX_PAYLOAD
                state = 0;
                if any(ham_syndrome(int2bits(w, 15)))
                    ne = ne + 1;
                else
                    nv = nv + 1;
                    last_data = floor(w / 16);       % word[14:4]
                end
            case 2                                   % RX_SKIP
                state = 0;
        end
    end
end
