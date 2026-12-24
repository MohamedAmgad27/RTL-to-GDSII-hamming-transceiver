
module parity_gen_0 ( data, parity );
  input [10:0] data;
  output [3:0] parity;
  wire   n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14;

  XOR2_X1 U3 ( .A(n1), .B(n2), .Z(parity[3]) );
  XOR2_X1 U4 ( .A(data[10]), .B(n3), .Z(n2) );
  XOR2_X1 U5 ( .A(n4), .B(n5), .Z(parity[2]) );
  XOR2_X1 U6 ( .A(n6), .B(n7), .Z(n5) );
  XOR2_X1 U7 ( .A(data[2]), .B(data[10]), .Z(n7) );
  XOR2_X1 U8 ( .A(data[4]), .B(n8), .Z(n4) );
  XOR2_X1 U9 ( .A(data[9]), .B(data[7]), .Z(n8) );
  XOR2_X1 U10 ( .A(n9), .B(n10), .Z(parity[1]) );
  XOR2_X1 U11 ( .A(n11), .B(n1), .Z(n10) );
  XOR2_X1 U12 ( .A(data[4]), .B(data[6]), .Z(n1) );
  XOR2_X1 U13 ( .A(data[3]), .B(n12), .Z(n9) );
  XOR2_X1 U14 ( .A(data[9]), .B(data[8]), .Z(n12) );
  XOR2_X1 U15 ( .A(n6), .B(n13), .Z(parity[0]) );
  XOR2_X1 U16 ( .A(data[8]), .B(n3), .Z(n13) );
  XOR2_X1 U17 ( .A(data[2]), .B(data[1]), .Z(n11) );
  XOR2_X1 U18 ( .A(data[3]), .B(data[5]), .Z(n6) );
  XNOR2_X1 U1 ( .A(n14), .B(n11), .ZN(n3) );
  XNOR2_X1 U2 ( .A(data[7]), .B(data[0]), .ZN(n14) );
endmodule


module SNPS_CLOCK_GATE_HIGH_tx ( CLK, EN, ENCLK );
  input CLK, EN;
  output ENCLK;
  wire   net79;

  DLL_X1 latch ( .D(EN), .GN(CLK), .Q(net79) );
  AND2_X1 main_gate ( .A1(net79), .A2(CLK), .ZN(ENCLK) );
endmodule


module tx ( clk, rst_n, tx_start, tx_data, tx_busy, tx_link_out );
  input [10:0] tx_data;
  output [14:0] tx_link_out;
  input clk, rst_n, tx_start;
  output tx_busy;
  wire   N32, N38, N40, net85, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11,
         n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22, n23, n24, n25,
         n26, n27, n28, n29;
  wire   [10:0] data_reg;
  wire   [3:0] data_parity;
  wire   [1:0] next_state;

  parity_gen_0 u_parity_gen ( .data(data_reg), .parity(data_parity) );
  SNPS_CLOCK_GATE_HIGH_tx clk_gate_data_reg_reg ( .CLK(clk), .EN(next_state[0]), .ENCLK(net85) );
  DFFR_X1 state_reg_0_ ( .D(next_state[0]), .CK(clk), .RN(n28), .Q(n27), .QN(
        n14) );
  DFFR_X1 data_reg_reg_10_ ( .D(tx_data[10]), .CK(net85), .RN(n29), .Q(
        data_reg[10]) );
  DFFR_X1 data_reg_reg_9_ ( .D(tx_data[9]), .CK(net85), .RN(n28), .Q(
        data_reg[9]) );
  DFFR_X1 data_reg_reg_8_ ( .D(tx_data[8]), .CK(net85), .RN(n28), .Q(
        data_reg[8]) );
  DFFR_X1 data_reg_reg_7_ ( .D(tx_data[7]), .CK(net85), .RN(n28), .Q(
        data_reg[7]) );
  DFFR_X1 data_reg_reg_6_ ( .D(tx_data[6]), .CK(net85), .RN(n28), .Q(
        data_reg[6]) );
  DFFR_X1 data_reg_reg_5_ ( .D(tx_data[5]), .CK(net85), .RN(n28), .Q(
        data_reg[5]) );
  DFFR_X1 data_reg_reg_4_ ( .D(tx_data[4]), .CK(net85), .RN(n28), .Q(
        data_reg[4]) );
  DFFR_X1 data_reg_reg_3_ ( .D(tx_data[3]), .CK(net85), .RN(n28), .Q(
        data_reg[3]) );
  DFFR_X1 data_reg_reg_2_ ( .D(tx_data[2]), .CK(net85), .RN(n28), .Q(
        data_reg[2]) );
  DFFR_X1 data_reg_reg_1_ ( .D(tx_data[1]), .CK(net85), .RN(n28), .Q(
        data_reg[1]) );
  DFFR_X1 data_reg_reg_0_ ( .D(tx_data[0]), .CK(net85), .RN(n28), .Q(
        data_reg[0]) );
  DFFR_X1 state_reg_1_ ( .D(next_state[1]), .CK(clk), .RN(rst_n), .QN(n1) );
  DFFR_X1 tx_link_out_reg_14_ ( .D(n5), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[14]) );
  DFFR_X1 tx_link_out_reg_13_ ( .D(n6), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[13]) );
  DFFR_X1 tx_link_out_reg_12_ ( .D(n7), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[12]) );
  DFFR_X1 tx_link_out_reg_11_ ( .D(n8), .CK(clk), .RN(n29), .Q(tx_link_out[11]) );
  DFFR_X1 tx_link_out_reg_10_ ( .D(n9), .CK(clk), .RN(n29), .Q(tx_link_out[10]) );
  DFFR_X1 tx_link_out_reg_9_ ( .D(n10), .CK(clk), .RN(n29), .Q(tx_link_out[9])
         );
  DFFR_X1 tx_link_out_reg_8_ ( .D(N40), .CK(clk), .RN(n29), .Q(tx_link_out[8])
         );
  DFFR_X1 tx_link_out_reg_7_ ( .D(n11), .CK(clk), .RN(n29), .Q(tx_link_out[7])
         );
  DFFR_X1 tx_link_out_reg_6_ ( .D(N38), .CK(clk), .RN(n29), .Q(tx_link_out[6])
         );
  DFFR_X1 tx_link_out_reg_5_ ( .D(n12), .CK(clk), .RN(n29), .Q(tx_link_out[5])
         );
  DFFR_X1 tx_link_out_reg_4_ ( .D(n13), .CK(clk), .RN(n29), .Q(tx_link_out[4])
         );
  DFFR_X1 tx_link_out_reg_3_ ( .D(n4), .CK(clk), .RN(n29), .Q(tx_link_out[3])
         );
  DFFR_X1 tx_link_out_reg_2_ ( .D(n3), .CK(clk), .RN(n29), .Q(tx_link_out[2])
         );
  DFFR_X1 tx_link_out_reg_1_ ( .D(n2), .CK(clk), .RN(n29), .Q(tx_link_out[1])
         );
  DFFR_X1 tx_link_out_reg_0_ ( .D(N32), .CK(clk), .RN(n28), .Q(tx_link_out[0])
         );
  SDFFR_X1 tx_busy_reg ( .D(n1), .SI(tx_start), .SE(n14), .CK(clk), .RN(rst_n), 
        .Q(tx_busy) );
  BUF_X1 U3 ( .A(rst_n), .Z(n29) );
  BUF_X1 U4 ( .A(rst_n), .Z(n28) );
  AND2_X1 U5 ( .A1(n1), .A2(n27), .ZN(next_state[1]) );
  AND2_X2 U6 ( .A1(tx_start), .A2(n14), .ZN(next_state[0]) );
  AND2_X1 U7 ( .A1(data_parity[0]), .A2(next_state[1]), .ZN(N32) );
  AND2_X1 U8 ( .A1(data_reg[2]), .A2(next_state[1]), .ZN(N38) );
  AND2_X1 U9 ( .A1(data_reg[4]), .A2(next_state[1]), .ZN(N40) );
  INV_X1 U10 ( .A(n26), .ZN(n2) );
  AOI21_X1 U11 ( .B1(next_state[1]), .B2(data_parity[1]), .A(next_state[0]), 
        .ZN(n26) );
  INV_X1 U12 ( .A(n25), .ZN(n3) );
  AOI21_X1 U13 ( .B1(next_state[1]), .B2(data_parity[2]), .A(next_state[0]), 
        .ZN(n25) );
  INV_X1 U14 ( .A(n24), .ZN(n4) );
  AOI21_X1 U15 ( .B1(next_state[1]), .B2(data_parity[3]), .A(next_state[0]), 
        .ZN(n24) );
  INV_X1 U16 ( .A(n23), .ZN(n13) );
  AOI21_X1 U17 ( .B1(next_state[1]), .B2(data_reg[0]), .A(next_state[0]), .ZN(
        n23) );
  INV_X1 U18 ( .A(n22), .ZN(n12) );
  AOI21_X1 U19 ( .B1(next_state[1]), .B2(data_reg[1]), .A(next_state[0]), .ZN(
        n22) );
  INV_X1 U20 ( .A(n21), .ZN(n11) );
  AOI21_X1 U21 ( .B1(next_state[1]), .B2(data_reg[3]), .A(next_state[0]), .ZN(
        n21) );
  INV_X1 U22 ( .A(n20), .ZN(n10) );
  AOI21_X1 U23 ( .B1(next_state[1]), .B2(data_reg[5]), .A(next_state[0]), .ZN(
        n20) );
  INV_X1 U24 ( .A(n19), .ZN(n9) );
  AOI21_X1 U25 ( .B1(next_state[1]), .B2(data_reg[6]), .A(next_state[0]), .ZN(
        n19) );
  INV_X1 U26 ( .A(n18), .ZN(n8) );
  AOI21_X1 U27 ( .B1(next_state[1]), .B2(data_reg[7]), .A(next_state[0]), .ZN(
        n18) );
  INV_X1 U28 ( .A(n17), .ZN(n7) );
  AOI21_X1 U29 ( .B1(next_state[1]), .B2(data_reg[8]), .A(next_state[0]), .ZN(
        n17) );
  INV_X1 U30 ( .A(n16), .ZN(n6) );
  AOI21_X1 U31 ( .B1(next_state[1]), .B2(data_reg[9]), .A(next_state[0]), .ZN(
        n16) );
  INV_X1 U32 ( .A(n15), .ZN(n5) );
  AOI21_X1 U33 ( .B1(next_state[1]), .B2(data_reg[10]), .A(next_state[0]), 
        .ZN(n15) );
endmodule


module SNPS_CLOCK_GATE_HIGH_rx ( CLK, EN, ENCLK );
  input CLK, EN;
  output ENCLK;
  wire   net64;

  DLL_X1 latch ( .D(EN), .GN(CLK), .Q(net64) );
  AND2_X1 main_gate ( .A1(net64), .A2(CLK), .ZN(ENCLK) );
endmodule


module parity_gen_1 ( data, parity );
  input [10:0] data;
  output [3:0] parity;
  wire   n15, n16, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28;

  XOR2_X1 U3 ( .A(n28), .B(n27), .Z(parity[3]) );
  XOR2_X1 U4 ( .A(data[10]), .B(n26), .Z(n27) );
  XOR2_X1 U5 ( .A(n25), .B(n24), .Z(parity[2]) );
  XOR2_X1 U6 ( .A(n23), .B(n22), .Z(n24) );
  XOR2_X1 U7 ( .A(data[2]), .B(data[10]), .Z(n22) );
  XOR2_X1 U8 ( .A(data[4]), .B(n21), .Z(n25) );
  XOR2_X1 U9 ( .A(data[9]), .B(data[7]), .Z(n21) );
  XOR2_X1 U10 ( .A(n20), .B(n19), .Z(parity[1]) );
  XOR2_X1 U11 ( .A(n18), .B(n28), .Z(n19) );
  XOR2_X1 U12 ( .A(data[4]), .B(data[6]), .Z(n28) );
  XOR2_X1 U13 ( .A(data[3]), .B(n17), .Z(n20) );
  XOR2_X1 U14 ( .A(data[9]), .B(data[8]), .Z(n17) );
  XOR2_X1 U15 ( .A(n23), .B(n16), .Z(parity[0]) );
  XOR2_X1 U16 ( .A(data[8]), .B(n26), .Z(n16) );
  XOR2_X1 U17 ( .A(data[2]), .B(data[1]), .Z(n18) );
  XOR2_X1 U18 ( .A(data[3]), .B(data[5]), .Z(n23) );
  XNOR2_X1 U1 ( .A(n15), .B(n18), .ZN(n26) );
  XNOR2_X1 U2 ( .A(data[7]), .B(data[0]), .ZN(n15) );
endmodule


module rx ( clk, rst_n, rx_link_in, rx_data, rx_valid, rx_error );
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n;
  output rx_valid, rx_error;
  wire   N22, net70, n1, n2, n3, n4, n5, n6, n7, n8, n9, n13, n14, n15, n16,
         n17, n18, n19, n20, n21, n220, n23, n10, n11, n12, n24;
  wire   [3:0] calc_parity;
  wire   [1:0] state;
  wire   [1:0] next_state;

  parity_gen_1 u_parity_gen ( .data(rx_link_in[14:4]), .parity(calc_parity) );
  SNPS_CLOCK_GATE_HIGH_rx clk_gate_rx_data_reg ( .CLK(clk), .EN(n2), .ENCLK(
        net70) );
  DFFR_X1 state_reg_0_ ( .D(next_state[0]), .CK(clk), .RN(rst_n), .Q(state[0]), 
        .QN(n4) );
  DFFR_X1 state_reg_1_ ( .D(next_state[1]), .CK(clk), .RN(rst_n), .Q(state[1]), 
        .QN(n3) );
  DFFR_X1 rx_error_reg ( .D(n1), .CK(clk), .RN(rst_n), .Q(rx_error) );
  DFFR_X1 rx_data_reg_10_ ( .D(rx_link_in[14]), .CK(net70), .RN(n24), .Q(
        rx_data[10]) );
  DFFR_X1 rx_data_reg_9_ ( .D(rx_link_in[13]), .CK(net70), .RN(n24), .Q(
        rx_data[9]) );
  DFFR_X1 rx_data_reg_8_ ( .D(rx_link_in[12]), .CK(net70), .RN(n24), .Q(
        rx_data[8]) );
  DFFR_X1 rx_data_reg_7_ ( .D(rx_link_in[11]), .CK(net70), .RN(n24), .Q(
        rx_data[7]) );
  DFFR_X1 rx_data_reg_6_ ( .D(rx_link_in[10]), .CK(net70), .RN(n24), .Q(
        rx_data[6]) );
  DFFR_X1 rx_data_reg_5_ ( .D(rx_link_in[9]), .CK(net70), .RN(n24), .Q(
        rx_data[5]) );
  DFFR_X1 rx_data_reg_4_ ( .D(rx_link_in[8]), .CK(net70), .RN(n24), .Q(
        rx_data[4]) );
  DFFR_X1 rx_data_reg_3_ ( .D(rx_link_in[7]), .CK(net70), .RN(n24), .Q(
        rx_data[3]) );
  DFFR_X1 rx_data_reg_2_ ( .D(rx_link_in[6]), .CK(net70), .RN(n24), .Q(
        rx_data[2]) );
  DFFR_X1 rx_data_reg_1_ ( .D(rx_link_in[5]), .CK(net70), .RN(n24), .Q(
        rx_data[1]) );
  DFFR_X1 rx_data_reg_0_ ( .D(rx_link_in[4]), .CK(net70), .RN(n24), .Q(
        rx_data[0]) );
  DFFR_X1 rx_valid_reg ( .D(N22), .CK(clk), .RN(n24), .Q(rx_valid) );
  NOR2_X1 U3 ( .A1(n19), .A2(n8), .ZN(N22) );
  INV_X1 U4 ( .A(n14), .ZN(n5) );
  INV_X1 U5 ( .A(n19), .ZN(n2) );
  INV_X1 U6 ( .A(n7), .ZN(n1) );
  AOI21_X1 U7 ( .B1(n8), .B2(n2), .A(next_state[1]), .ZN(n7) );
  BUF_X1 U8 ( .A(rst_n), .Z(n24) );
  NOR4_X1 U9 ( .A1(n18), .A2(rx_link_in[1]), .A3(rx_link_in[3]), .A4(
        rx_link_in[2]), .ZN(n17) );
  OR4_X1 U10 ( .A1(rx_link_in[4]), .A2(rx_link_in[5]), .A3(rx_link_in[7]), 
        .A4(rx_link_in[9]), .ZN(n18) );
  NOR3_X1 U11 ( .A1(rx_link_in[8]), .A2(rx_link_in[6]), .A3(rx_link_in[0]), 
        .ZN(n14) );
  NAND4_X1 U12 ( .A1(n20), .A2(n21), .A3(n220), .A4(n23), .ZN(n8) );
  XNOR2_X1 U13 ( .A(rx_link_in[2]), .B(calc_parity[2]), .ZN(n220) );
  XNOR2_X1 U14 ( .A(rx_link_in[1]), .B(calc_parity[1]), .ZN(n21) );
  XNOR2_X1 U15 ( .A(rx_link_in[0]), .B(calc_parity[0]), .ZN(n20) );
  XNOR2_X1 U16 ( .A(rx_link_in[3]), .B(calc_parity[3]), .ZN(n23) );
  NOR3_X1 U17 ( .A1(n6), .A2(state[1]), .A3(state[0]), .ZN(next_state[0]) );
  NAND2_X1 U18 ( .A1(state[0]), .A2(n3), .ZN(n19) );
  AND4_X1 U19 ( .A1(n9), .A2(n6), .A3(n4), .A4(n3), .ZN(next_state[1]) );
  NAND3_X1 U20 ( .A1(n15), .A2(n16), .A3(n17), .ZN(n9) );
  NOR3_X1 U21 ( .A1(rx_link_in[12]), .A2(rx_link_in[14]), .A3(rx_link_in[13]), 
        .ZN(n16) );
  NOR3_X1 U22 ( .A1(n5), .A2(rx_link_in[11]), .A3(rx_link_in[10]), .ZN(n15) );
  AND3_X1 U23 ( .A1(rx_link_in[3]), .A2(rx_link_in[2]), .A3(rx_link_in[4]), 
        .ZN(n13) );
  OR3_X1 U24 ( .A1(n10), .A2(n11), .A3(n12), .ZN(n6) );
  NAND3_X1 U25 ( .A1(rx_link_in[1]), .A2(rx_link_in[13]), .A3(rx_link_in[14]), 
        .ZN(n10) );
  NAND4_X1 U26 ( .A1(n14), .A2(rx_link_in[10]), .A3(rx_link_in[11]), .A4(
        rx_link_in[12]), .ZN(n11) );
  NAND4_X1 U27 ( .A1(n13), .A2(rx_link_in[9]), .A3(rx_link_in[5]), .A4(
        rx_link_in[7]), .ZN(n12) );
endmodule


module transceiver_top ( clk, rst_n, tx_start, tx_data, tx_busy, tx_link_out, 
        rx_link_in, rx_data, rx_valid, rx_error );
  input [10:0] tx_data;
  output [14:0] tx_link_out;
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n, tx_start;
  output tx_busy, rx_valid, rx_error;


  tx u_tx ( .clk(clk), .rst_n(rst_n), .tx_start(tx_start), .tx_data(tx_data), 
        .tx_busy(tx_busy), .tx_link_out(tx_link_out) );
  rx u_rx ( .clk(clk), .rst_n(rst_n), .rx_link_in(rx_link_in), .rx_data(
        rx_data), .rx_valid(rx_valid), .rx_error(rx_error) );
endmodule

