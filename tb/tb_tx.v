`timescale 1ns/1ps
//==============================================================================
// Testbench : tb_tx
// DUT       : tx
// Strategy  : cycle-accurate checks of tx_link_out / tx_busy.
//   T1  reset values
//   T2  single clean packet (HDR then PAYLOAD then IDLE), exact timing
//   T3  tx_data changes during the frame -> payload must stay the latched value
//   T4  tx_start held high -> back-to-back packets, each with its own header
//   T5  tx_start pulsed only during the PAYLOAD cycle -> second packet follows
//   T6  idle holds 15'h0000 while tx_start = 0
//   T7  asynchronous reset in the middle of a frame, then a clean packet
//   T8  special payloads: 0x000, 0x7FF, 0x7EB (== header data)
//   T9  constrained-random regression vs a cycle-accurate behavioural model
//   T10 MATLAB golden vectors (tx_vectors.txt from run_golden_model.m):
//       'data header_word payload_word', all 2048 payloads; +TXVEC=<path> overrides the name
//==============================================================================
module tb_tx;
    reg         clk = 0, rst_n = 0, tx_start = 0;
    reg  [10:0] tx_data = 0;
    wire        tx_busy;
    wire [14:0] tx_link_out;

    tx dut (.clk(clk), .rst_n(rst_n), .tx_start(tx_start), .tx_data(tx_data),
            .tx_busy(tx_busy), .tx_link_out(tx_link_out));

    always #5 clk = ~clk;

    localparam [14:0] HDR_WORD = 15'h7EBE;
    integer errors = 0, checks = 0;

    // Independent parity reference (H-matrix columns)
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

    task expect_out;
        input [14:0]      l;
        input             b;
        input [8*28-1:0]  msg;
        begin
            checks = checks + 1;
            if (tx_link_out !== l || tx_busy !== b) begin
                errors = errors + 1;
                $display("[%0t] FAIL %0s : link=%h busy=%b  expected link=%h busy=%b",
                         $time, msg, tx_link_out, tx_busy, l, b);
            end
        end
    endtask

    // ---------------- behavioural reference model (for T9) ----------------
    reg [1:0]  ms;  reg [10:0] md;
    reg [14:0] exp_link; reg exp_busy;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin ms <= 0; md <= 0; exp_link <= 0; exp_busy <= 0; end
        else case (ms)
            0: if (tx_start) begin ms <= 1; md <= tx_data; exp_link <= HDR_WORD; exp_busy <= 1; end
               else          begin exp_link <= 0; exp_busy <= 0; end
            1: begin ms <= 2; exp_link <= cw(md); exp_busy <= 1; end
            2: if (tx_start) begin ms <= 1; md <= tx_data; exp_link <= HDR_WORD; exp_busy <= 1; end
               else          begin ms <= 0; exp_link <= 0; exp_busy <= 0; end
            default: ms <= 0;
        endcase
    end

    // one clean packet, tx_start pulsed for 1 cycle
    task packet;
        input [10:0] d;
        input [8*28-1:0] nm;
        begin
            @(negedge clk); tx_start = 1; tx_data = d;               // edge P0 samples start
            @(negedge clk); tx_start = 0; expect_out(HDR_WORD, 1, nm);
            @(negedge clk);                expect_out(cw(d),   1, nm);
            @(negedge clk);                expect_out(15'h0000,0, nm);
        end
    endtask

    integer n, fd, r, nvec;
    reg [10:0] vd;
    reg [14:0] vh, vpw;
    reg [8*256-1:0] vecfile;
    initial begin
        $dumpfile("tb_tx.vcd"); $dumpvars(0, tb_tx);

        // T1 reset
        #12; expect_out(15'h0000, 0, "T1 reset values");
        @(negedge clk); @(negedge clk); rst_n = 1;
        @(negedge clk); expect_out(15'h0000, 0, "T1 idle after reset");

        // T2 single clean packet
        packet(11'h123, "T2 clean packet 123");
        packet(11'h555, "T2 clean packet 555");

        // T3 data change during frame must not affect the payload
        @(negedge clk); tx_start = 1; tx_data = 11'h2AA;
        @(negedge clk); tx_start = 0; tx_data = 11'h155; expect_out(HDR_WORD, 1, "T3 hdr");
        @(negedge clk); tx_data = 11'h7FF;               expect_out(cw(11'h2AA), 1, "T3 payload latched");
        @(negedge clk);                                  expect_out(15'h0000, 0, "T3 idle");

        // T4 held start -> A,B,C back-to-back, each with its own header
        @(negedge clk); tx_start = 1; tx_data = 11'h0AA;                 // latched @P0
        @(negedge clk);                                  expect_out(HDR_WORD,1,"T4 hdrA");
        @(negedge clk); tx_data = 11'h1BB;               expect_out(cw(11'h0AA),1,"T4 payA"); // latched @P2
        @(negedge clk);                                  expect_out(HDR_WORD,1,"T4 hdrB");
        @(negedge clk); tx_data = 11'h2CC;               expect_out(cw(11'h1BB),1,"T4 payB"); // latched @P4
        @(negedge clk);                                  expect_out(HDR_WORD,1,"T4 hdrC");
        @(negedge clk); tx_start = 0;                    expect_out(cw(11'h2CC),1,"T4 payC");
        @(negedge clk);                                  expect_out(15'h0000,0,"T4 idle");

        // T5 start asserted only while in PAYLOAD
        @(negedge clk); tx_start = 1; tx_data = 11'h111;
        @(negedge clk); tx_start = 0;                    expect_out(HDR_WORD,1,"T5 hdr1");
        @(negedge clk); tx_start = 1; tx_data = 11'h222; expect_out(cw(11'h111),1,"T5 pay1");
        @(negedge clk); tx_start = 0;                    expect_out(HDR_WORD,1,"T5 hdr2");
        @(negedge clk);                                  expect_out(cw(11'h222),1,"T5 pay2");
        @(negedge clk);                                  expect_out(15'h0000,0,"T5 idle");

        // T6 idle stays quiet
        for (n = 0; n < 5; n = n + 1) begin
            @(negedge clk); tx_data = $random; expect_out(15'h0000,0,"T6 idle quiet");
        end

        // T7 async reset in the middle of a frame
        @(negedge clk); tx_start = 1; tx_data = 11'h3C3;
        @(negedge clk); tx_start = 0;                    expect_out(HDR_WORD,1,"T7 hdr");
        #2 rst_n = 0; #1;                                expect_out(15'h0000,0,"T7 async reset");
        @(negedge clk);                                  expect_out(15'h0000,0,"T7 held in reset");
        rst_n = 1;
        packet(11'h3C3, "T7 packet after reset");

        // T8 special payloads
        packet(11'h000, "T8 payload 000");
        packet(11'h7FF, "T8 payload 7FF");
        packet(11'h7EB, "T8 payload == header data");

        // T9 random regression vs model (compare every cycle)
        for (n = 0; n < 5000; n = n + 1) begin
            @(negedge clk);
            checks = checks + 1;
            if (tx_link_out !== exp_link || tx_busy !== exp_busy) begin
                errors = errors + 1;
                $display("[%0t] FAIL T9 random: link=%h busy=%b exp link=%h busy=%b",
                         $time, tx_link_out, tx_busy, exp_link, exp_busy);
            end
            tx_start = ($random % 3) != 0;   // ~66% high -> long bursts and gaps
            tx_data  = $random;
        end

        // T10 MATLAB vectors: "data header_word payload_word" per line (tx_vectors.txt)
        tx_start = 0;
        repeat (4) @(negedge clk);                    // let the TX return to idle
        if (!$value$plusargs("TXVEC=%s", vecfile)) vecfile = "tx_vectors.txt";
        fd = $fopen(vecfile, "r");
        if (fd == 0) begin
            $display("MATLAB TX vectors not found -> T10 SKIPPED (copy tx_vectors.txt to the sim directory or use +TXVEC=<path>)");
        end else begin
            nvec = 0;
            while (!$feof(fd)) begin
                r = $fscanf(fd, "%h %h %h\n", vd, vh, vpw);
                if (r == 3) begin
                    nvec = nvec + 1;
                    @(negedge clk); tx_start = 1; tx_data = vd;
                    @(negedge clk); tx_start = 0; expect_out(vh,  1, "T10 MATLAB header");
                    @(negedge clk);               expect_out(vpw, 1, "T10 MATLAB payload");
                    @(negedge clk);               expect_out(15'h0000, 0, "T10 MATLAB idle");
                end
            end
            $fclose(fd);
            $display("MATLAB TX vectors: %0d packets compared", nvec);
        end

        $display("--------------------------------------------------");
        $display("tb_tx : %0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("tb_tx : PASS"); else $display("tb_tx : FAIL");
        $finish;
    end
endmodule
