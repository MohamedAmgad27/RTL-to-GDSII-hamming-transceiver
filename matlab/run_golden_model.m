%% RUN_GOLDEN_MODEL  Part I golden reference for the Hamming (15,11) transceiver
%
%  1. Header word from the spec equations
%  2. Inspection of known codewords and of MATLAB's encode() bit ordering
%  3. Cross-check of the spec equations against encode() for all 2048 data words
%  4. Error-free and erroneous cases: detection statistics (1,2,3,4+ bit errors)
%  5. Export of the vector files read by the Verilog testbenches
%
%  Needs: Communications Toolbox (encode, hammgen).  Run from this folder.
%  Outputs (same folder): golden_results.txt, detection_vs_weight.png and
%     parity_vectors.txt  tx_vectors.txt  rx_vectors.txt  matlab_vectors.txt
%  Bit order everywhere: MSB first, codeword = [D10 ... D0 P3 P2 P1 P0].

clear; clc; close all;
if exist('OCTAVE_VERSION', 'builtin') ~= 0
    pkg load communications;
end
outdir = fileparts(mfilename('fullpath'));
if isempty(outdir), outdir = pwd; end
logfile = fullfile(outdir, 'golden_results.txt');
if exist(logfile, 'file'), delete(logfile); end
diary(logfile); diary on;
if exist('rng', 'file') ~= 0, rng(2026, 'twister'); else rand('twister', 2026); end

fprintf('Hamming (15,11) golden model   (%s)\n', datestr(now));

%% 1. Header word -------------------------------------------------------------
HDR  = ham_header();
hcw  = ham_encode(int2bits(hex2dec('7EB'), 11));
fprintf('\n=== 1. Header word ===\n');
fprintf('Header data 11''h7EB -> parity 4''h%X -> header word 15''h%04X\n', bits2int(hcw(12:15)), HDR);
assert(HDR == hex2dec('7EBE'), 'Header word is not 15''h7EBE - check the parity equations');

%% 2. Known codeword inspection ----------------------------------------------
fprintf('\n=== 2. Known codewords: project spec vs MATLAB encode() ===\n');
test_data = [hex2dec('7EB') hex2dec('000') hex2dec('7FF') hex2dec('123')];
for t = 1:numel(test_data)
    d  = test_data(t);
    cw = ham_encode(int2bits(d, 11));
    [mcw, used] = matlab_hamming_encode(int2bits(d, 11));      % msg = [D10 ... D0]
    fprintf('data 11''h%03X\n', d);
    fprintf('  project  {DATA | P3 P2 P1 P0}      : %s | %s   = 15''h%04X\n', char(cw(1:11) + 48), char(cw(12:15) + 48), bits2int(cw));
    fprintf('  MATLAB   [parity(4) | message(11)] : %s | %s\n', char(mcw(1:4) + 48), char(mcw(5:15) + 48));
    fprintf('  MATLAB with parity moved to the end : %s | %s   = 15''h%04X\n', char(mcw(5:15) + 48), char(mcw(1:4) + 48), bits2int([mcw(5:15) mcw(1:4)]));
end
fprintf('(encoder used: %s)\n', used);

%% 3. Cross-check against MATLAB's Hamming code (all 2048 data words) ----------
fprintf('\n=== 3. Cross-check against MATLAB encode() ===\n');
D        = int2bits((0:2047)', 11);              % all 2048 data words, [D10 ... D0]
cw_proj  = ham_encode(D);                        % project codewords {DATA, P3..P0}
[mcw, used] = matlab_hamming_encode(D);          % MATLAB codewords, message = [D10 ... D0]
m_first = sum(all([mcw(:, 5:15) mcw(:, 1:4)] == cw_proj, 2));   % MATLAB layout [parity | message]
m_last  = sum(all(mcw == cw_proj, 2));                          % MATLAB layout [message | parity]
fprintf('Encoder used: %s\n', used);
fprintf('MATLAB codeword with parity moved from the front to the back equals the project codeword\n');
fprintf('  for %d / 2048 data words.   (MATLAB output used unchanged: %d / 2048)\n', m_first, m_last);
if m_first == 2048
    fprintf('RESULT: MATLAB layout is [p1 p2 p3 p4 | D10..D0]; p1..p4 equal P3 P2 P1 P0 of the spec.\n');
    fprintf('        Only the PARITY POSITION differs -> project equations CONSISTENT with encode().\n');
elseif m_last == 2048
    fprintf('RESULT: MATLAB layout is [D10..D0 | P3..P0] on this installation -> CONSISTENT, no reordering needed.\n');
else
    fprintf('RESULT: MISMATCH between the project equations and MATLAB encode() -> CHECK THE MODEL\n');
end
assert(m_first == 2048 || m_last == 2048, 'Project parity equations disagree with MATLAB encode()');

%% 4. Error-free and erroneous cases -----------------------------------------
fprintf('\n=== 4. Error detection simulation ===\n');
cw_all = ham_encode(D);                           % 2048 x 15
syn0   = ham_syndrome(cw_all);
fprintf('Error-free : %d codewords checked, %d false alarms\n', size(cw_all, 1), sum(any(syn0, 2)));

fprintf('End-to-end, every data word x every error pattern:\n');
for w = 1:2
    idx = nchoosek(1:15, w);
    undet = 0;
    for r = 1:size(idx, 1)
        e = zeros(1, 15);  e(idx(r, :)) = 1;
        rcv = mod(cw_all + repmat(e, size(cw_all, 1), 1), 2);
        undet = undet + sum(~any(ham_syndrome(rcv), 2));
    end
    total = 2048 * size(idx, 1);
    fprintf('  %d-bit errors: %7d cases, %d undetected  (detection rate %.4f %%)\n', w, total, undet, 100 * (total - undet) / total);
end

fprintf('All error patterns by weight (syndrome is data independent, so all 2^15-1 patterns are classified):\n');
fprintf('  weight   patterns   undetected   detection rate\n');
rate = zeros(1, 15);
for w = 1:15
    idx = nchoosek(1:15, w);
    E = zeros(size(idx, 1), 15);
    for r = 1:size(idx, 1), E(r, idx(r, :)) = 1; end
    und = sum(~any(ham_syndrome(E), 2));
    rate(w) = 100 * (size(E, 1) - und) / size(E, 1);
    fprintf('  %6d   %8d   %10d   %10.2f %%\n', w, size(E, 1), und, rate(w));
end
fprintf('=> all 1-bit and 2-bit errors are detected (minimum distance 3); some 3+ bit errors\n');
fprintf('   map onto another valid codeword and go undetected.\n');
try
    fh = figure('Visible', 'off');
    bar(1:15, rate);  grid on;  ylim([0 105]);
    xlabel('Number of bit errors in the 15-bit word');  ylabel('Detection rate (%)');
    title('Hamming (15,11): error detection vs error weight');
    saveas(fh, fullfile(outdir, 'detection_vs_weight.png'));  close(fh);
    fprintf('Figure saved: detection_vs_weight.png\n');
catch
    fprintf('(figure could not be created in this environment)\n');
end

%% 5. Vector files for the testbenches -----------------------------------------
fprintf('\n=== 5. Vector files ===\n');

% 5a parity vectors: data parity
fid = fopen(fullfile(outdir, 'parity_vectors.txt'), 'w');
for d = 0:2047
    p = bits2int(ham_parity(int2bits(d, 11)));
    fprintf(fid, '%03x %x\n', d, p);
end
fclose(fid);
fprintf('parity_vectors.txt : 2048 lines  (data parity)\n');

% 5b TX vectors: data header_word payload_word
fid = fopen(fullfile(outdir, 'tx_vectors.txt'), 'w');
for d = 0:2047
    pay = bits2int(ham_encode(int2bits(d, 11)));
    fprintf(fid, '%03x %04x %04x\n', d, HDR, pay);
end
fclose(fid);
fprintf('tx_vectors.txt     : 2048 lines  (data header_word payload_word)\n');

% 5c RX vectors: word0 word1 exp_valid exp_error exp_data   (each followed by 3 idle words)
NRX = 3000;
fid = fopen(fullfile(outdir, 'rx_vectors.txt'), 'w');
cat0 = [1 1 1 2 3 4 5 6 7];          % header-side categories (weighted towards a good header)
for n = 1:NRX
    d   = randi([0 2047]);
    pay = bits2int(ham_encode(int2bits(d, 11)));
    switch cat0(randi(numel(cat0)))
        case 1, w0 = HDR;                                  % valid header
        case 2, w0 = bitxor(HDR, rand_mask(1));            % 1-bit error
        case 3, w0 = bitxor(HDR, rand_mask(2));            % 2-bit error
        case 4, w0 = 0;                                    % idle word
        case 5, w0 = randi([0 32767]);                     % random word
        case 6, w0 = bits2int(ham_encode(int2bits(randi([0 2047]), 11)));  % valid codeword, not the header
        case 7, w0 = bitxor(HDR, rand_mask(3));            % 3-bit error
    end
    switch randi(7)
        case 1, w1 = pay;                                  % valid payload
        case 2, w1 = bitxor(pay, rand_mask(1));
        case 3, w1 = bitxor(pay, rand_mask(2));
        case 4, w1 = HDR;                                  % payload word equal to the header word
        case 5, w1 = 0;
        case 6, w1 = randi([0 32767]);
        case 7, w1 = bitxor(pay, rand_mask(3));
    end
    [nv, ne, ld] = rx_model([w0 w1 0 0 0]);
    ed = 0;  if nv > 0, ed = ld; end
    fprintf(fid, '%04x %04x %d %d %03x\n', w0, w1, nv, ne, ed);
end
fclose(fid);
fprintf('rx_vectors.txt     : %d lines  (word0 word1 exp_valid exp_error exp_data)\n', NRX);

% 5d top-level vectors: data header_mask payload_mask exp_valid exp_error exp_data
V = zeros(0, 3);
spec = [hex2dec('123') 0 0; hex2dec('123') hex2dec('0010') 0; hex2dec('123') 0 hex2dec('0100'); ...
        hex2dec('123') hex2dec('4002') 0; hex2dec('123') 0 hex2dec('2008'); ...
        hex2dec('7EB') 0 0; hex2dec('7EB') hex2dec('0004') 0; hex2dec('7EB') 0 hex2dec('0001'); ...
        0 0 0; hex2dec('7FF') 0 0];
V = [V; spec];                                           % required spec cases
V = [V; [(0:2047)', zeros(2048, 2)]];                    % every clean payload
for w = 1:2                                              % all 1-bit / 2-bit errors, header and payload
    idx = nchoosek(1:15, w);
    for r = 1:size(idx, 1)
        m = sum(2 .^ (idx(r, :) - 1));
        V = [V; hex2dec('2A5') m 0; hex2dec('2A5') 0 m];
    end
end
idx = nchoosek(1:15, 3);                                 % all 3-bit payload errors (some alias to a codeword)
for r = 1:size(idx, 1)
    V = [V; hex2dec('155') 0 sum(2 .^ (idx(r, :) - 1))];
end
for n = 1:1500                                           % random mix of 0/1/2-bit errors
    V = [V; randi([0 2047]) rand_mask(randi([0 2])) rand_mask(randi([0 2]))];
end
fid = fopen(fullfile(outdir, 'matlab_vectors.txt'), 'w');
nundet = 0;
for n = 1:size(V, 1)
    [ev, ee, ed] = golden_packet(V(n, 1), V(n, 2), V(n, 3));
    if ev > 0 && V(n, 3) ~= 0 && V(n, 2) == 0, nundet = nundet + 1; end
    fprintf(fid, '%03x %04x %04x %d %d %03x\n', V(n, 1), V(n, 2), V(n, 3), ev, ee, ed);
end
fclose(fid);
fprintf('matlab_vectors.txt : %d lines  (data hdr_mask pay_mask exp_valid exp_error exp_data)\n', size(V, 1));
fprintf('   of which %d are payload-error patterns that alias to a valid codeword (undetected, >=3 bit errors)\n', nundet);

fprintf('\nDone. Copy the four *_vectors.txt files to the simulation directory.\n');
diary off;
