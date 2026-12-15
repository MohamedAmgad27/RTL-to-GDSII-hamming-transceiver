`timescale 1ns/1ps
//==============================================================================
// Testbench : tb_transceiver_top
// DUT       : transceiver_top   (TX looped back into RX through an error mask)
//
//   rx_link_in = tx_link_out ^ err_mask
//
// Strategy
//   S1  cycle-exact latency of a clean packet (tx_start -> rx_valid)
//   S2  required spec cases:  clean, 1-bit header error, 1-bit payload error,
//       2-bit header error, 2-bit payload error, payload == header (7EB)
//   S3  all 15 single-bit and all 105 double-bit errors, header and payload
//   S4  back-to-back burst with tx_start held (clean) -> 3 valid, in order
//   S5  back-to-back burst with errors (bad header A, bad payload B, clean C)
//   S6  constrained-random regression (0/1/2-bit masks) vs built-in model
//   S7  MATLAB vector file (matlab_vectors.txt, written by run_golden_model.m):
//       +VECFILE=<path> overrides the default name; skipped if the file is missing
//
// Vector / result file format (one packet per line, all hex except flags):
//     data[10:0]  hdr_mask[14:0]  pay_mask[14:0]  exp_valid  exp_error  exp_data
//     e.g.  123 0000 0000 1 0 123
//   exp_data is 000 when exp_valid = 0.   Errors with 3+ flipped bits may alias to a
//   valid codeword (exp_valid = 1 with the corrupted data) - MATLAB models this too.
//   The DUT results are written to rtl_results.txt in the SAME format, so the
//   two files can be compared directly:   diff matlab_vectors.txt rtl_results.txt
//==============================================================================
module tb_transceiver_top;
    reg         clk = 0, rst_n = 0;
    reg         tx_start = 0;
    reg  [10:0] tx_data  = 0;
    reg  [14:0] err_mask = 0;
    wire        tx_busy;
    wire [14:0] tx_link_out;
    wire [14:0] rx_link_in = tx_link_out ^ err_mask;
    wire [10:0] rx_data;
    wire        rx_valid, rx_error;

    transceiver_top dut (
        .clk(clk), .rst_n(rst_n),
        .tx_start(tx_start), .tx_data(tx_data), .tx_busy(tx_busy), .tx_link_out(tx_link_out),
        .rx_link_in(rx_link_in), .rx_data(rx_data), .rx_valid(rx_valid), .rx_error(rx_error)
    );

    always #5 clk = ~clk;

    localparam [14:0] HDR_WORD = 15'h7EBE;
    integer errors = 0, checks = 0;

    // ---------------- independent reference functions ----------------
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

    // expected {valid,error} for one packet (header word then payload word)
    function [1:0] exp_res;
        input [10:0] d; input [14:0] hm; input [14:0] pm;
        reg [14:0] h, p;
        begin
            h = HDR_WORD ^ hm;
            p = cw(d) ^ pm;
            if (h != HDR_WORD)                                  exp_res = 2'b01; // bad header: 1 error, payload skipped
            else if ((pref(p[14:4]) ^ p[3:0]) == 4'b0000)       exp_res = 2'b10; // valid
            else                                                exp_res = 2'b01; // payload error
        end
    endfunction

    // ---------------- output monitor ----------------
    integer nv, ne, vn;
    time    t_pkt;
    reg [10:0] last_data;
    reg [10:0] vlog [0:15];
    always @(posedge clk) begin
        if (rx_valid) begin nv = nv + 1; last_data = rx_data; if (vn < 16) vlog[vn] = rx_data; vn = vn + 1; end
        if (rx_error) ne = ne + 1;
        if (rx_valid && rx_error) begin
            errors = errors + 1; $display("[%0t] FAIL: rx_valid and rx_error together", $time);
        end
    end

    // one packet with error masks applied on the header word / payload word
    task send_packet;
        input [10:0] d; input [14:0] hm; input [14:0] pm;
        begin
            nv = 0; ne = 0; vn = 0;
            @(negedge clk); t_pkt = $time; tx_start = 1; tx_data = d; err_mask = 0;   // P0 samples start
            @(negedge clk); tx_start = 0;              err_mask = hm;  // header on link
            @(negedge clk);                            err_mask = pm;  // payload on link
            @(negedge clk);                            err_mask = 0;
            repeat (3) @(negedge clk);
        end
    endtask

    task check_pkt;
        input [10:0] d; input [14:0] hm; input [14:0] pm; input [8*30-1:0] msg;
        reg [1:0] e;
        begin
            e = exp_res(d, hm, pm);
            checks = checks + 1;
            if (nv !== e[1] || ne !== e[0] || (e[1] && last_data !== d)) begin
                errors = errors + 1;
                $display("[%0t] FAIL %0s : d=%h hm=%h pm=%h  valid=%0d(exp %0d) error=%0d(exp %0d) data=%h",
                         $time, msg, d, hm, pm, nv, e[1], ne, e[0], last_data);
            end
        end
    endtask

    task run_case;
        input [10:0] d; input [14:0] hm; input [14:0] pm; input [8*30-1:0] msg;
        begin
            send_packet(d, hm, pm);
            check_pkt(d, hm, pm, msg);
            $display("  %0s : d=%h hm=%h pm=%h -> valid=%0d error=%0d data=%h   (starts at %0t)",
                     msg, d, hm, pm, nv, ne, (nv ? last_data : 11'h000), t_pkt);
        end
    endtask

    task quiet_case;       // same as run_case, no per-case print (loops)
        input [10:0] d; input [14:0] hm; input [14:0] pm; input [8*30-1:0] msg;
        begin send_packet(d, hm, pm); check_pkt(d, hm, pm, msg); end
    endtask

    function [14:0] rnd_mask;   // 0, 1 or 2 random bit flips
        input integer kind;
        integer a, b;
        begin
            a = ($random & 32'h7FFFFFFF) % 15;
            b = ($random & 32'h7FFFFFFF) % 15;
            if (b == a) b = (a + 1) % 15;
            case (kind)
                0: rnd_mask = 15'h0000;
                1: rnd_mask = 15'd1 << a;
                default: rnd_mask = (15'd1 << a) | (15'd1 << b);
            endcase
        end
    endfunction

    // ---------------- main sequence ----------------
    integer i, j, n, fd, fo, r, kind_h, kind_p, vec_n, vec_bad;
    reg [10:0] vd, ved;  reg [14:0] vhm, vpm;  integer vev, vee;
    reg [8*256-1:0] vecfile;
    reg [10:0] rd;

    initial begin
        $timeformat(-9, 0, " ns", 8);
        $dumpfile("tb_transceiver_top.vcd"); $dumpvars(0, tb_transceiver_top);
        nv = 0; ne = 0; vn = 0; last_data = 0;
        repeat (3) @(negedge clk); rst_n = 1;
        repeat (2) @(negedge clk);

        // ---- S1 cycle-exact latency of a clean packet ----
        $display("\n[S1] cycle-exact latency   (t = %0t)", $time);
        @(negedge clk); tx_start = 1; tx_data = 11'h1A5;                                   // n0
        @(negedge clk); tx_start = 0; checks = checks + 1;                                 // n1
        if (tx_link_out !== HDR_WORD || tx_busy !== 1'b1) begin errors = errors + 1; $display("FAIL S1 header cycle"); end
        @(negedge clk); checks = checks + 1;                                               // n2
        if (tx_link_out !== cw(11'h1A5) || tx_busy !== 1'b1 || rx_valid !== 1'b0) begin errors = errors + 1; $display("FAIL S1 payload cycle"); end
        @(negedge clk); checks = checks + 1;                                               // n3
        if (rx_valid !== 1'b1 || rx_error !== 1'b0 || rx_data !== 11'h1A5 || tx_busy !== 1'b0 || tx_link_out !== 15'h0) begin
            errors = errors + 1; $display("FAIL S1 result cycle: valid=%b error=%b data=%h", rx_valid, rx_error, rx_data);
        end
        @(negedge clk); checks = checks + 1;
        if (rx_valid !== 1'b0 || rx_error !== 1'b0) begin errors = errors + 1; $display("FAIL S1 pulse width"); end
        repeat (3) @(negedge clk);

        // ---- S2 required spec cases ----
        $display("\n[S2] required cases   (t = %0t)", $time);
        run_case(11'h123, 15'h0000, 15'h0000, "S2 clean packet");
        run_case(11'h123, 15'h0010, 15'h0000, "S2 1-bit header error");
        run_case(11'h123, 15'h0000, 15'h0100, "S2 1-bit payload error");
        run_case(11'h123, 15'h4002, 15'h0000, "S2 2-bit header error");
        run_case(11'h123, 15'h0000, 15'h2008, "S2 2-bit payload error");
        run_case(11'h7EB, 15'h0000, 15'h0000, "S2 payload == header");
        run_case(11'h7EB, 15'h0004, 15'h0000, "S2 hdr error, payload==hdr");
        run_case(11'h7EB, 15'h0000, 15'h0001, "S2 payload==hdr + 1-bit err");
        run_case(11'h000, 15'h0000, 15'h0000, "S2 payload 000");
        run_case(11'h7FF, 15'h0000, 15'h0000, "S2 payload 7FF");

        // ---- S3 exhaustive 1-bit and 2-bit errors ----
        $display("\n[S3] exhaustive single / double bit errors   (t = %0t)", $time);
        for (i = 0; i < 15; i = i + 1) begin
            quiet_case(11'h2A5, 15'd1 << i, 15'd0, "S3 hdr 1-bit");
            quiet_case(11'h2A5, 15'd0, 15'd1 << i, "S3 pay 1-bit");
            for (j = i + 1; j < 15; j = j + 1) begin
                quiet_case(11'h2A5, (15'd1 << i) | (15'd1 << j), 15'd0, "S3 hdr 2-bit");
                quiet_case(11'h2A5, 15'd0, (15'd1 << i) | (15'd1 << j), "S3 pay 2-bit");
            end
        end
        $display("  done");

        // ---- S4 clean back-to-back burst (tx_start held) ----
        $display("\n[S4] clean back-to-back burst   (t = %0t)", $time);
        nv = 0; ne = 0; vn = 0; err_mask = 0;
        @(negedge clk); tx_start = 1; tx_data = 11'h0AA;       // n0
        @(negedge clk);                                         // n1
        @(negedge clk); tx_data = 11'h1BB;                      // n2
        @(negedge clk);                                         // n3
        @(negedge clk); tx_data = 11'h2CC;                      // n4
        @(negedge clk);                                         // n5
        @(negedge clk); tx_start = 0;                           // n6
        repeat (6) @(negedge clk);
        checks = checks + 1;
        if (nv !== 3 || ne !== 0 || vlog[0] !== 11'h0AA || vlog[1] !== 11'h1BB || vlog[2] !== 11'h2CC) begin
            errors = errors + 1; $display("FAIL S4: valid=%0d error=%0d  %h %h %h", nv, ne, vlog[0], vlog[1], vlog[2]);
        end else $display("  3 packets received in order (0AA, 1BB, 2CC)");

        // ---- S5 burst with errors: bad header A, bad payload B, clean C ----
        $display("\n[S5] burst with errors   (t = %0t)", $time);
        nv = 0; ne = 0; vn = 0;
        @(negedge clk); tx_start = 1; tx_data = 11'h0AA;                 // n0
        @(negedge clk); err_mask = 15'h0020;                             // n1  hdr A on link (1-bit error)
        @(negedge clk); err_mask = 15'h0000; tx_data = 11'h1BB;          // n2  pay A on link
        @(negedge clk);                                                  // n3  hdr B
        @(negedge clk); err_mask = 15'h0200; tx_data = 11'h2CC;          // n4  pay B on link (1-bit error)
        @(negedge clk); err_mask = 15'h0000;                             // n5  hdr C
        @(negedge clk); tx_start = 0;                                    // n6  pay C
        repeat (6) @(negedge clk);
        checks = checks + 1;
        if (nv !== 1 || ne !== 2 || last_data !== 11'h2CC) begin
            errors = errors + 1; $display("FAIL S5: valid=%0d(exp 1) error=%0d(exp 2) data=%h(exp 2CC)", nv, ne, last_data);
        end else $display("  A: header error (payload skipped), B: payload error, C: valid 2CC");

        // ---- S6 random regression ----
        $display("\n[S6] random regression (3000 packets)");
        for (n = 0; n < 3000; n = n + 1) begin
            rd = $random;
            kind_h = ($random & 32'h7FFFFFFF) % 3;
            kind_p = ($random & 32'h7FFFFFFF) % 3;
            quiet_case(rd, rnd_mask(kind_h), rnd_mask(kind_p), "S6 random");
        end
        $display("  done");

        // ---- S7 MATLAB vector file ----
        $display("\n[S7] MATLAB vector file");
        if (!$value$plusargs("VECFILE=%s", vecfile)) vecfile = "matlab_vectors.txt";
        fd = $fopen(vecfile, "r");
        if (fd == 0) begin
            $display("  vector file not found -> S7 SKIPPED (copy matlab_vectors.txt to the simulation directory or use +VECFILE=<path>)");
        end else begin
            fo = $fopen("rtl_results.txt", "w");
            vec_n = 0; vec_bad = 0;
            while (!$feof(fd)) begin
                r = $fscanf(fd, "%h %h %h %d %d %h\n", vd, vhm, vpm, vev, vee, ved);
                if (r == 6) begin
                    send_packet(vd, vhm, vpm);
                    vec_n = vec_n + 1; checks = checks + 1;
                    $fwrite(fo, "%03h %04h %04h %0d %0d %03h\n", vd, vhm, vpm, nv, ne, (nv ? last_data : 11'h000));
                    if (nv !== vev || ne !== vee || (vev && last_data !== ved)) begin
                        errors = errors + 1; vec_bad = vec_bad + 1;
                        $display("  MISMATCH vs MATLAB line %0d: d=%h hm=%h pm=%h  rtl: v=%0d e=%0d d=%h | matlab: v=%0d e=%0d d=%h",
                                 vec_n, vd, vhm, vpm, nv, ne, last_data, vev, vee, ved);
                    end
                end
            end
            $fclose(fd); $fclose(fo);
            $display("  %0d vectors compared with MATLAB, %0d mismatches (results in rtl_results.txt)", vec_n, vec_bad);
        end

        $display("\n--------------------------------------------------");
        $display("simulation ends at %0t", $time);
        $display("tb_transceiver_top : %0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("tb_transceiver_top : PASS"); else $display("tb_transceiver_top : FAIL");
        $finish;
    end
endmodule
