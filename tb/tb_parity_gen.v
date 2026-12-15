`timescale 1ns/1ps
//==============================================================================
// Testbench : tb_parity_gen
// DUT       : parity_gen
// Strategy  : 1) Exhaustive check of all 2048 inputs against an independent
//                reference (H-matrix column form, derived from the spec
//                equations, NOT a copy of the RTL expressions).
//             2) Spec check: parity(11'h7EB) = 4'hE  (header word 15'h7EBE).
//             3) Code-property check: for every data word, every 1-bit and
//                every 2-bit error pattern on the 15-bit codeword gives a
//                NON-ZERO syndrome (min distance >= 3 -> single/double error
//                detection as required by the spec).
//             4) MATLAB golden vectors (parity_vectors.txt from run_golden_model.m):
//                every line 'data parity' is compared with the DUT. Optional file,
//                use +PARVEC=<path> to override the default name.
//==============================================================================
module tb_parity_gen;
    reg  [10:0] data;
    wire [3:0]  parity;
    integer errors, checks, d, i, j;
    reg [14:0] cw, rcv;
    reg [3:0]  syn;
    integer fd, r, nvec, nbad;
    reg [10:0] vd;
    reg [3:0]  vp;
    reg [8*256-1:0] vecfile;

    parity_gen dut (.data(data), .parity(parity));

    // Reference: each data bit contributes a fixed 4-bit column {P3,P2,P1,P0}
    //  D0:1001 D1:1011 D2:1111 D3:0111 D4:1110 D5:0101
    //  D6:1010 D7:1101 D8:0011 D9:0110 D10:1100
    function [3:0] pref;
        input [10:0] dd;
        integer k;
        reg [3:0] col;
        begin
            pref = 4'b0000;
            for (k = 0; k < 11; k = k + 1) begin
                case (k)
                    0:  col = 4'b1001;  1:  col = 4'b1011;
                    2:  col = 4'b1111;  3:  col = 4'b0111;
                    4:  col = 4'b1110;  5:  col = 4'b0101;
                    6:  col = 4'b1010;  7:  col = 4'b1101;
                    8:  col = 4'b0011;  9:  col = 4'b0110;
                    default: col = 4'b1100;   // D10
                endcase
                if (dd[k]) pref = pref ^ col;
            end
        end
    endfunction

    initial begin
        $dumpfile("tb_parity_gen.vcd");
        $dumpvars(0, tb_parity_gen);
        errors = 0; checks = 0;

        // 1) exhaustive
        for (d = 0; d < 2048; d = d + 1) begin
            data = d[10:0]; #1;
            checks = checks + 1;
            if (parity !== pref(data)) begin
                errors = errors + 1;
                $display("FAIL exhaustive: data=%h got=%h exp=%h", data, parity, pref(data));
            end
        end

        // 2) header parity from the spec
        data = 11'h7EB; #1;
        checks = checks + 1;
        if (parity !== 4'hE) begin
            errors = errors + 1;
            $display("FAIL header parity: got=%h exp=E", parity);
        end

        // 3) error-detection property using the DUT as the parity engine
        for (d = 0; d < 2048; d = d + 1) begin
            data = d[10:0]; #1;
            cw = {data, parity};
            for (i = 0; i < 15; i = i + 1) begin
                rcv = cw ^ (15'd1 << i);
                data = rcv[14:4]; #1;
                syn = parity ^ rcv[3:0];
                checks = checks + 1;
                if (syn === 4'b0000) begin
                    errors = errors + 1;
                    $display("FAIL 1-bit error undetected: d=%h bit=%0d", d[10:0], i);
                end
                for (j = i + 1; j < 15; j = j + 1) begin
                    rcv = cw ^ (15'd1 << i) ^ (15'd1 << j);
                    data = rcv[14:4]; #1;
                    syn = parity ^ rcv[3:0];
                    checks = checks + 1;
                    if (syn === 4'b0000) begin
                        errors = errors + 1;
                        $display("FAIL 2-bit error undetected: d=%h bits=%0d,%0d", d[10:0], i, j);
                    end
                end
            end
        end

        // 4) MATLAB vectors: "data parity" per line (parity_vectors.txt)
        if (!$value$plusargs("PARVEC=%s", vecfile)) vecfile = "parity_vectors.txt";
        fd = $fopen(vecfile, "r");
        if (fd == 0) begin
            $display("MATLAB parity vectors not found -> section 4 SKIPPED (copy parity_vectors.txt to the sim directory or use +PARVEC=<path>)");
        end else begin
            nvec = 0; nbad = 0;
            while (!$feof(fd)) begin
                r = $fscanf(fd, "%h %h\n", vd, vp);
                if (r == 2) begin
                    data = vd; #1;
                    nvec = nvec + 1; checks = checks + 1;
                    if (parity !== vp) begin
                        errors = errors + 1; nbad = nbad + 1;
                        if (nbad <= 10) $display("MISMATCH vs MATLAB: data=%h rtl=%h matlab=%h", vd, parity, vp);
                    end
                end
            end
            $fclose(fd);
            $display("MATLAB parity vectors: %0d compared, %0d mismatches", nvec, nbad);
        end

        $display("--------------------------------------------------");
        $display("tb_parity_gen : %0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("tb_parity_gen : PASS");
        else             $display("tb_parity_gen : FAIL");
        $finish;
    end
endmodule
