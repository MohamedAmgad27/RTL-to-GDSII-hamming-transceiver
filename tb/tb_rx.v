`timescale 1ns/1ps
//==============================================================================
// Testbench : tb_rx
// DUT       : rx
// Strategy  : drive rx_link_in directly, count rx_valid / rx_error pulses.
//   R1  reset / idle words -> no outputs
//   R2  clean packet
//   R3  1-bit error in header   (all 15 positions) -> exactly 1 error, no valid
//   R4  1-bit error in payload  (all 15 positions) -> exactly 1 error, no valid
//   R5  2-bit errors in header  (all 105 pairs)
//   R6  2-bit errors in payload (all 105 pairs)
//   R7  payload == header data (word 15'h7EBE as payload) -> valid, no false trigger
//   R8  bad header followed by a payload equal to the header word -> payload skipped
//   R9  valid codeword that is not the header (e.g. data 0x123) -> bad header
//   R10 back-to-back packets with no idle gap
//   R11 reset in the middle of a frame
//   R12 random words vs cycle-accurate behavioural model
//   R13 MATLAB golden vectors (rx_vectors.txt from run_golden_model.m):
//       'word0 word1 exp_valid exp_error exp_data'; each vector is followed by 3 idle
//       words; +RXVEC=<path> overrides the file name
//==============================================================================
module tb_rx;
    reg         clk = 0, rst_n = 0;
    reg  [14:0] rx_link_in = 0;
    wire [10:0] rx_data;
    wire        rx_valid, rx_error;

    rx dut (.clk(clk), .rst_n(rst_n), .rx_link_in(rx_link_in),
            .rx_data(rx_data), .rx_valid(rx_valid), .rx_error(rx_error));

    always #5 clk = ~clk;

    localparam [14:0] HDR_WORD = 15'h7EBE;
    integer errors = 0, checks = 0;
    integer nv, ne;
    reg [10:0] last_data;

    function [3:0] pref;
        input [10:0] dd;
        integer k; reg [3:0] col;
        begin
            pref = 4'b0000;
            for (k = 0; k < 11; k = k + 1) begin
                case (k)
                    0: col = 4'b1001; 1: col = 4'b1011; 2: col = 4'b1111;
                    3: col = 4'b0111; 4: col = 4'b1110; 5: col = 4'b0101;
                    6: col = 4'b1010; 7: col = 4'b1101; 8: col = 4'b0011;
                    9: col = 4'b0110; default: col = 4'b1100;
                endcase
                if (dd[k]) pref = pref ^ col;
            end
        end
    endfunction
    function [14:0] cw; input [10:0] dd; begin cw = {dd, pref(dd)}; end endfunction

    // pulse counters + protocol check (never valid & error together)
    always @(posedge clk) begin
        if (rx_valid) begin nv = nv + 1; last_data = rx_data; end
        if (rx_error) ne = ne + 1;
        if (rx_valid && rx_error) begin
            errors = errors + 1;
            $display("[%0t] FAIL: rx_valid and rx_error high together", $time);
        end
    end

    task word; input [14:0] w; begin @(negedge clk); rx_link_in = w; end endtask

    // header word, payload word, then idle
    task pkt; input [14:0] w0; input [14:0] w1;
        begin
            nv = 0; ne = 0;
            word(w0); word(w1); word(15'h0000); word(15'h0000); word(15'h0000);
        end
    endtask

    task check;
        input integer ev; input integer ee; input [8*28-1:0] msg;
        begin
            checks = checks + 1;
            if (nv !== ev || ne !== ee) begin
                errors = errors + 1;
                $display("[%0t] FAIL %0s : valid=%0d (exp %0d)  error=%0d (exp %0d)",
                         $time, msg, nv, ev, ne, ee);
            end
        end
    endtask

    // ---------------- behavioural reference model (for R12) ----------------
    reg [1:0] ms; reg exp_valid, exp_error; reg [10:0] exp_data;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin ms <= 0; exp_valid <= 0; exp_error <= 0; exp_data <= 0; end
        else begin
            exp_valid <= 0; exp_error <= 0;
            case (ms)
                0: if (rx_link_in == HDR_WORD) ms <= 1;
                   else if (rx_link_in != 0) begin ms <= 2; exp_error <= 1; end
                1: begin
                       ms <= 0; exp_data <= rx_link_in[14:4];
                       if ((pref(rx_link_in[14:4]) ^ rx_link_in[3:0]) != 0) exp_error <= 1;
                       else exp_valid <= 1;
                   end
                2: ms <= 0;
                default: ms <= 0;
            endcase
        end
    end

    integer i, j, r, k;
    integer fd, nvec, nbad, vev, vee;
    reg [14:0] vw0, vw1;
    reg [10:0] ved;
    reg [8*256-1:0] vecfile;
    reg [14:0] w;
    initial begin
        $dumpfile("tb_rx.vcd"); $dumpvars(0, tb_rx);
        nv = 0; ne = 0; last_data = 0;

        // R1 reset + idle
        repeat (3) @(negedge clk); rst_n = 1;
        pkt(15'h0000, 15'h0000); check(0, 0, "R1 idle words");

        // R2 clean packets
        pkt(HDR_WORD, cw(11'h123)); check(1, 0, "R2 clean 123");
        if (last_data !== 11'h123) begin errors = errors + 1; $display("FAIL R2 data %h", last_data); end
        pkt(HDR_WORD, cw(11'h000)); check(1, 0, "R2 clean 000");
        pkt(HDR_WORD, cw(11'h7FF)); check(1, 0, "R2 clean 7FF");

        // R3 / R4 single-bit errors, all positions
        for (i = 0; i < 15; i = i + 1) begin
            pkt(HDR_WORD ^ (15'd1 << i), cw(11'h2A5)); check(0, 1, "R3 hdr 1-bit error");
            pkt(HDR_WORD, cw(11'h2A5) ^ (15'd1 << i)); check(0, 1, "R4 payload 1-bit error");
        end

        // R5 / R6 double-bit errors, all pairs
        for (i = 0; i < 15; i = i + 1)
            for (j = i + 1; j < 15; j = j + 1) begin
                pkt(HDR_WORD ^ (15'd1 << i) ^ (15'd1 << j), cw(11'h1D3)); check(0, 1, "R5 hdr 2-bit error");
                pkt(HDR_WORD, cw(11'h1D3) ^ (15'd1 << i) ^ (15'd1 << j)); check(0, 1, "R6 payload 2-bit error");
            end

        // R7 payload data == header data (payload word is exactly 15'h7EBE)
        pkt(HDR_WORD, cw(11'h7EB)); check(1, 0, "R7 payload==header");
        if (last_data !== 11'h7EB) begin errors = errors + 1; $display("FAIL R7 data %h", last_data); end

        // R8 bad header, payload equal to the header word must be discarded
        pkt(HDR_WORD ^ 15'h0008, cw(11'h7EB)); check(0, 1, "R8 skip hdr-like payload");
        pkt(HDR_WORD, cw(11'h321));            check(1, 0, "R8 recovery after skip");

        // R9 valid codeword that is not the header
        pkt(cw(11'h123), cw(11'h456)); check(0, 1, "R9 non-header codeword");

        // R10 back-to-back packets without idle gap
        nv = 0; ne = 0;
        word(HDR_WORD); word(cw(11'h0AA));
        word(HDR_WORD); word(cw(11'h1BB));
        word(HDR_WORD); word(cw(11'h2CC));
        word(15'h0000); word(15'h0000); word(15'h0000);
        check(3, 0, "R10 back-to-back x3");
        if (last_data !== 11'h2CC) begin errors = errors + 1; $display("FAIL R10 last data %h", last_data); end

        // R11 reset in the middle of a frame, then a clean packet
        nv = 0; ne = 0;
        word(HDR_WORD);
        @(negedge clk); #2 rst_n = 0; #1; rx_link_in = cw(11'h123);
        checks = checks + 1;
        if (rx_valid !== 0 || rx_error !== 0) begin errors = errors + 1; $display("FAIL R11 outputs after reset"); end
        @(negedge clk); rx_link_in = 0; rst_n = 1;
        word(0); word(0);
        pkt(HDR_WORD, cw(11'h2B7)); check(1, 0, "R11 packet after reset");

        // R12 random words vs model: mix of headers, codewords, flips, garbage
        for (k = 0; k < 20000; k = k + 1) begin
            @(negedge clk);
            checks = checks + 1;
            if (rx_valid !== exp_valid || rx_error !== exp_error || rx_data !== exp_data) begin
                errors = errors + 1;
                $display("[%0t] FAIL R12: valid=%b/%b error=%b/%b data=%h/%h (dut/exp)",
                         $time, rx_valid, exp_valid, rx_error, exp_error, rx_data, exp_data);
            end
            r = $random & 7;
            case (r)
                0: rx_link_in = 15'h0000;
                1, 2: rx_link_in = HDR_WORD;
                3: rx_link_in = cw($random);
                4: rx_link_in = cw($random) ^ (15'd1 << (($random & 32'h7FFFFFFF) % 15));
                5: rx_link_in = HDR_WORD ^ (15'd1 << (($random & 32'h7FFFFFFF) % 15));
                default: rx_link_in = $random;
            endcase
        end

        // R13 MATLAB vectors: "word0 word1 exp_valid exp_error exp_data" (rx_vectors.txt)
        rx_link_in = 0;
        repeat (4) @(negedge clk);                    // make sure the RX is idle
        if (!$value$plusargs("RXVEC=%s", vecfile)) vecfile = "rx_vectors.txt";
        fd = $fopen(vecfile, "r");
        if (fd == 0) begin
            $display("MATLAB RX vectors not found -> R13 SKIPPED (copy rx_vectors.txt to the sim directory or use +RXVEC=<path>)");
        end else begin
            nvec = 0; nbad = 0;
            while (!$feof(fd)) begin
                r = $fscanf(fd, "%h %h %d %d %h\n", vw0, vw1, vev, vee, ved);
                if (r == 5) begin
                    pkt(vw0, vw1);
                    nvec = nvec + 1; checks = checks + 1;
                    if (nv !== vev || ne !== vee || (vev && last_data !== ved)) begin
                        errors = errors + 1; nbad = nbad + 1;
                        if (nbad <= 10)
                            $display("MISMATCH vs MATLAB line %0d: w0=%h w1=%h  rtl: v=%0d e=%0d d=%h | matlab: v=%0d e=%0d d=%h",
                                     nvec, vw0, vw1, nv, ne, last_data, vev, vee, ved);
                    end
                end
            end
            $fclose(fd);
            $display("MATLAB RX vectors: %0d compared, %0d mismatches", nvec, nbad);
        end

        $display("--------------------------------------------------");
        $display("tb_rx : %0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("tb_rx : PASS"); else $display("tb_rx : FAIL");
        $finish;
    end
endmodule
