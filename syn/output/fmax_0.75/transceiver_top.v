
module parity_gen_0 ( data, parity );
  input [10:0] data;
  output [3:0] parity;
  wire   n1, n2, n3, n4, n5, n6, n8, n9, n10, n11, n12, n13, n14, n7, n15;

  XOR2_X1 U3 ( .A(n1), .B(n2), .Z(parity[3]) );
  XOR2_X1 U4 ( .A(n3), .B(data[10]), .Z(n2) );
  XOR2_X1 U5 ( .A(n4), .B(n5), .Z(parity[2]) );
  XOR2_X1 U8 ( .A(data[4]), .B(n8), .Z(n4) );
  XOR2_X1 U9 ( .A(data[9]), .B(data[7]), .Z(n8) );
  XOR2_X1 U10 ( .A(n9), .B(n10), .Z(parity[1]) );
  XOR2_X1 U11 ( .A(n7), .B(n1), .Z(n10) );
  XOR2_X1 U12 ( .A(data[4]), .B(data[6]), .Z(n1) );
  XOR2_X1 U13 ( .A(data[3]), .B(n12), .Z(n9) );
  XOR2_X1 U14 ( .A(data[9]), .B(data[8]), .Z(n12) );
  XOR2_X1 U15 ( .A(n6), .B(n13), .Z(parity[0]) );
  XOR2_X1 U16 ( .A(data[8]), .B(n3), .Z(n13) );
  XOR2_X1 U17 ( .A(data[2]), .B(data[1]), .Z(n11) );
  XOR2_X1 U18 ( .A(data[3]), .B(data[5]), .Z(n6) );
  XOR2_X1 U1 ( .A(data[2]), .B(data[1]), .Z(n7) );
  XNOR2_X1 U2 ( .A(n6), .B(n15), .ZN(n5) );
  XNOR2_X1 U6 ( .A(data[2]), .B(data[10]), .ZN(n15) );
  XNOR2_X1 U7 ( .A(n14), .B(n11), .ZN(n3) );
  XNOR2_X1 U19 ( .A(data[7]), .B(data[0]), .ZN(n14) );
endmodule


module tx ( clk, rst_n, tx_start, tx_data, tx_busy, tx_link_out );
  input [10:0] tx_data;
  output [14:0] tx_link_out;
  input clk, rst_n, tx_start;
  output tx_busy;
  wire   next_state_1_, N32, N33, N34, N35, N38, N40, n1, n2, n3, n4, n5, n6,
         n7, n8, n9, n10, n11, n12, n13, n14, n15, n16, n17, n18, n19, n20,
         n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31, n320, n330,
         n340, n350, n36, n37, n380, n39, n400, n41, n42, n43, n44, n45, n46,
         n47, n48, n49, n50, n51;
  wire   [10:0] data_reg;
  wire   [3:0] data_parity;

  parity_gen_0 u_parity_gen ( .data(data_reg), .parity(data_parity) );
  DFFR_X1 state_reg_0_ ( .D(n48), .CK(clk), .RN(n50), .Q(n49), .QN(n23) );
  DFFR_X1 data_reg_reg_0_ ( .D(n20), .CK(clk), .RN(n50), .Q(data_reg[0]) );
  DFFR_X1 data_reg_reg_1_ ( .D(n18), .CK(clk), .RN(n50), .Q(data_reg[1]) );
  DFFR_X1 data_reg_reg_2_ ( .D(n17), .CK(clk), .RN(n50), .Q(data_reg[2]) );
  DFFR_X1 data_reg_reg_3_ ( .D(n15), .CK(clk), .RN(n50), .Q(data_reg[3]) );
  DFFR_X1 data_reg_reg_4_ ( .D(n14), .CK(clk), .RN(n50), .Q(data_reg[4]) );
  DFFR_X1 data_reg_reg_5_ ( .D(n12), .CK(clk), .RN(n50), .Q(data_reg[5]) );
  DFFR_X1 data_reg_reg_6_ ( .D(n10), .CK(clk), .RN(n50), .Q(data_reg[6]) );
  DFFR_X1 data_reg_reg_7_ ( .D(n8), .CK(clk), .RN(n50), .Q(data_reg[7]) );
  DFFR_X1 data_reg_reg_8_ ( .D(n6), .CK(clk), .RN(n50), .Q(data_reg[8]) );
  DFFR_X1 data_reg_reg_9_ ( .D(n4), .CK(clk), .RN(n50), .Q(data_reg[9]) );
  DFFR_X1 data_reg_reg_10_ ( .D(n2), .CK(clk), .RN(n50), .Q(data_reg[10]) );
  DFFR_X1 state_reg_1_ ( .D(next_state_1_), .CK(clk), .RN(n51), .QN(n1) );
  DFFR_X1 tx_link_out_reg_14_ ( .D(n3), .CK(clk), .RN(n51), .Q(tx_link_out[14]) );
  DFFR_X1 tx_link_out_reg_13_ ( .D(n5), .CK(clk), .RN(n51), .Q(tx_link_out[13]) );
  DFFR_X1 tx_link_out_reg_12_ ( .D(n7), .CK(clk), .RN(n51), .Q(tx_link_out[12]) );
  DFFR_X1 tx_link_out_reg_11_ ( .D(n9), .CK(clk), .RN(n51), .Q(tx_link_out[11]) );
  DFFR_X1 tx_link_out_reg_10_ ( .D(n11), .CK(clk), .RN(n51), .Q(
        tx_link_out[10]) );
  DFFR_X1 tx_link_out_reg_9_ ( .D(n13), .CK(clk), .RN(n51), .Q(tx_link_out[9])
         );
  DFFR_X1 tx_link_out_reg_8_ ( .D(N40), .CK(clk), .RN(n51), .Q(tx_link_out[8])
         );
  DFFR_X1 tx_link_out_reg_7_ ( .D(n16), .CK(clk), .RN(n51), .Q(tx_link_out[7])
         );
  DFFR_X1 tx_link_out_reg_6_ ( .D(N38), .CK(clk), .RN(n51), .Q(tx_link_out[6])
         );
  DFFR_X1 tx_link_out_reg_5_ ( .D(n19), .CK(clk), .RN(n51), .Q(tx_link_out[5])
         );
  DFFR_X1 tx_link_out_reg_4_ ( .D(n21), .CK(clk), .RN(n51), .Q(tx_link_out[4])
         );
  DFFR_X1 tx_link_out_reg_3_ ( .D(N35), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[3]) );
  DFFR_X1 tx_link_out_reg_2_ ( .D(N34), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[2]) );
  DFFR_X1 tx_link_out_reg_1_ ( .D(N33), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[1]) );
  DFFR_X1 tx_link_out_reg_0_ ( .D(N32), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[0]) );
  SDFFR_X1 tx_busy_reg ( .D(n1), .SI(tx_start), .SE(n23), .CK(clk), .RN(rst_n), 
        .Q(tx_busy) );
  INV_X1 U3 ( .A(n25), .ZN(n48) );
  INV_X1 U4 ( .A(n25), .ZN(n22) );
  BUF_X1 U5 ( .A(rst_n), .Z(n51) );
  BUF_X1 U6 ( .A(rst_n), .Z(n50) );
  AND2_X1 U7 ( .A1(n1), .A2(n49), .ZN(next_state_1_) );
  NAND2_X2 U8 ( .A1(tx_start), .A2(n23), .ZN(n25) );
  NAND2_X1 U9 ( .A1(n25), .A2(n45), .ZN(N35) );
  NAND2_X1 U10 ( .A1(data_parity[3]), .A2(next_state_1_), .ZN(n45) );
  NAND2_X1 U11 ( .A1(n25), .A2(n47), .ZN(N33) );
  NAND2_X1 U12 ( .A1(data_parity[1]), .A2(next_state_1_), .ZN(n47) );
  NAND2_X1 U13 ( .A1(n25), .A2(n46), .ZN(N34) );
  NAND2_X1 U14 ( .A1(data_parity[2]), .A2(next_state_1_), .ZN(n46) );
  INV_X1 U15 ( .A(n350), .ZN(n2) );
  AOI22_X1 U16 ( .A1(n25), .A2(data_reg[10]), .B1(n22), .B2(tx_data[10]), .ZN(
        n350) );
  INV_X1 U17 ( .A(n340), .ZN(n4) );
  AOI22_X1 U18 ( .A1(n25), .A2(data_reg[9]), .B1(n22), .B2(tx_data[9]), .ZN(
        n340) );
  INV_X1 U19 ( .A(n330), .ZN(n6) );
  AOI22_X1 U20 ( .A1(n25), .A2(data_reg[8]), .B1(n22), .B2(tx_data[8]), .ZN(
        n330) );
  INV_X1 U21 ( .A(n320), .ZN(n8) );
  AOI22_X1 U22 ( .A1(n25), .A2(data_reg[7]), .B1(n22), .B2(tx_data[7]), .ZN(
        n320) );
  INV_X1 U23 ( .A(n31), .ZN(n10) );
  AOI22_X1 U24 ( .A1(n25), .A2(data_reg[6]), .B1(n22), .B2(tx_data[6]), .ZN(
        n31) );
  INV_X1 U25 ( .A(n30), .ZN(n12) );
  AOI22_X1 U26 ( .A1(n25), .A2(data_reg[5]), .B1(n22), .B2(tx_data[5]), .ZN(
        n30) );
  INV_X1 U27 ( .A(n29), .ZN(n14) );
  AOI22_X1 U28 ( .A1(n25), .A2(data_reg[4]), .B1(n22), .B2(tx_data[4]), .ZN(
        n29) );
  INV_X1 U29 ( .A(n27), .ZN(n17) );
  AOI22_X1 U30 ( .A1(n25), .A2(data_reg[2]), .B1(n22), .B2(tx_data[2]), .ZN(
        n27) );
  INV_X1 U31 ( .A(n28), .ZN(n15) );
  AOI22_X1 U32 ( .A1(n25), .A2(data_reg[3]), .B1(n22), .B2(tx_data[3]), .ZN(
        n28) );
  INV_X1 U33 ( .A(n26), .ZN(n18) );
  AOI22_X1 U34 ( .A1(n25), .A2(data_reg[1]), .B1(n22), .B2(tx_data[1]), .ZN(
        n26) );
  INV_X1 U35 ( .A(n24), .ZN(n20) );
  AOI22_X1 U36 ( .A1(n25), .A2(data_reg[0]), .B1(n22), .B2(tx_data[0]), .ZN(
        n24) );
  AND2_X1 U37 ( .A1(data_parity[0]), .A2(next_state_1_), .ZN(N32) );
  AND2_X1 U38 ( .A1(data_reg[2]), .A2(next_state_1_), .ZN(N38) );
  AND2_X1 U39 ( .A1(data_reg[4]), .A2(next_state_1_), .ZN(N40) );
  INV_X1 U40 ( .A(n44), .ZN(n21) );
  AOI21_X1 U41 ( .B1(data_reg[0]), .B2(next_state_1_), .A(n22), .ZN(n44) );
  INV_X1 U42 ( .A(n43), .ZN(n19) );
  AOI21_X1 U43 ( .B1(data_reg[1]), .B2(next_state_1_), .A(n22), .ZN(n43) );
  INV_X1 U44 ( .A(n42), .ZN(n16) );
  AOI21_X1 U45 ( .B1(data_reg[3]), .B2(next_state_1_), .A(n48), .ZN(n42) );
  INV_X1 U46 ( .A(n41), .ZN(n13) );
  AOI21_X1 U47 ( .B1(data_reg[5]), .B2(next_state_1_), .A(n48), .ZN(n41) );
  INV_X1 U48 ( .A(n400), .ZN(n11) );
  AOI21_X1 U49 ( .B1(data_reg[6]), .B2(next_state_1_), .A(n48), .ZN(n400) );
  INV_X1 U50 ( .A(n39), .ZN(n9) );
  AOI21_X1 U51 ( .B1(data_reg[7]), .B2(next_state_1_), .A(n48), .ZN(n39) );
  INV_X1 U52 ( .A(n380), .ZN(n7) );
  AOI21_X1 U53 ( .B1(data_reg[8]), .B2(next_state_1_), .A(n48), .ZN(n380) );
  INV_X1 U54 ( .A(n37), .ZN(n5) );
  AOI21_X1 U55 ( .B1(data_reg[9]), .B2(next_state_1_), .A(n48), .ZN(n37) );
  INV_X1 U56 ( .A(n36), .ZN(n3) );
  AOI21_X1 U57 ( .B1(data_reg[10]), .B2(next_state_1_), .A(n48), .ZN(n36) );
endmodule


module parity_gen_1 ( data, parity );
  input [10:0] data;
  output [3:0] parity;
  wire   n4, n8, n9, n10, net741, net799, net1010, net997, net995, net1199,
         net1242, net744, net1235, net1234, net1014, net1011, n7, n6, net1237,
         n1, n2, n3, n5;

  XOR2_X1 U10 ( .A(n9), .B(n10), .Z(parity[1]) );
  XOR2_X1 U18 ( .A(data[3]), .B(data[5]), .Z(n6) );
  CLKBUF_X1 U1 ( .A(data[1]), .Z(n1) );
  XNOR2_X1 U2 ( .A(data[2]), .B(data[0]), .ZN(net1014) );
  XNOR2_X1 U3 ( .A(data[4]), .B(data[6]), .ZN(n5) );
  XNOR2_X1 U4 ( .A(data[9]), .B(data[8]), .ZN(net744) );
  INV_X1 U5 ( .A(data[9]), .ZN(net799) );
  INV_X1 U6 ( .A(data[10]), .ZN(net997) );
  INV_X1 U7 ( .A(n6), .ZN(net1234) );
  XNOR2_X1 U8 ( .A(net995), .B(n3), .ZN(parity[3]) );
  XNOR2_X1 U9 ( .A(n5), .B(net1199), .ZN(n3) );
  XNOR2_X1 U11 ( .A(n5), .B(net1010), .ZN(n10) );
  XNOR2_X1 U12 ( .A(n2), .B(data[8]), .ZN(net1237) );
  XNOR2_X1 U13 ( .A(net1237), .B(net1014), .ZN(net1235) );
  XNOR2_X1 U14 ( .A(data[1]), .B(data[7]), .ZN(n2) );
  XNOR2_X1 U15 ( .A(net1242), .B(n1), .ZN(net1011) );
  XOR2_X1 U16 ( .A(data[1]), .B(data[2]), .Z(net1010) );
  BUF_X1 U17 ( .A(data[7]), .Z(net1242) );
  XNOR2_X1 U19 ( .A(net1235), .B(net1234), .ZN(parity[0]) );
  XNOR2_X1 U20 ( .A(n6), .B(n7), .ZN(net741) );
  XNOR2_X1 U21 ( .A(net1014), .B(net1011), .ZN(net995) );
  XNOR2_X1 U22 ( .A(data[3]), .B(net744), .ZN(n9) );
  XNOR2_X1 U23 ( .A(data[2]), .B(net997), .ZN(n7) );
  XNOR2_X1 U24 ( .A(net1242), .B(net799), .ZN(n8) );
  CLKBUF_X1 U25 ( .A(data[10]), .Z(net1199) );
  XOR2_X1 U26 ( .A(n8), .B(data[4]), .Z(n4) );
  XNOR2_X1 U27 ( .A(n4), .B(net741), .ZN(parity[2]) );
endmodule


module rx ( clk, rst_n, rx_link_in, rx_data, rx_valid, rx_error );
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n;
  output rx_valid, rx_error;
  wire   next_state_0_, N22, N23, n2, n3, n4, n7, n8, n9, n10, n12, n14, n15,
         n16, n17, n19, n20, n220, n24, n25, n27, n30, n31, n32, n33, n34, n35,
         n36, n37, n38, n39, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54,
         n55, net598, net596, net608, net757, net764, n44, n43, n42, n41, n40,
         n18, n1, n5, n6;
  wire   [3:0] calc_parity;
  wire   [1:0] state;

  parity_gen_1 u_parity_gen ( .data(rx_link_in[14:4]), .parity(calc_parity) );
  DFFR_X1 state_reg_0_ ( .D(next_state_0_), .CK(clk), .RN(n6), .Q(state[0]), 
        .QN(n4) );
  DFFR_X1 state_reg_1_ ( .D(n2), .CK(clk), .RN(n6), .Q(state[1]), .QN(n3) );
  DFFR_X1 rx_data_reg_10_ ( .D(n55), .CK(clk), .RN(n6), .Q(rx_data[10]) );
  DFFR_X1 rx_data_reg_9_ ( .D(n54), .CK(clk), .RN(n6), .Q(rx_data[9]) );
  DFFR_X1 rx_data_reg_8_ ( .D(n53), .CK(clk), .RN(n6), .Q(rx_data[8]) );
  DFFR_X1 rx_data_reg_7_ ( .D(n52), .CK(clk), .RN(n6), .Q(rx_data[7]) );
  DFFR_X1 rx_data_reg_6_ ( .D(n51), .CK(clk), .RN(n6), .Q(rx_data[6]) );
  DFFR_X1 rx_data_reg_5_ ( .D(n50), .CK(clk), .RN(n6), .Q(rx_data[5]) );
  DFFR_X1 rx_data_reg_4_ ( .D(n49), .CK(clk), .RN(n6), .Q(rx_data[4]) );
  DFFR_X1 rx_data_reg_3_ ( .D(n48), .CK(clk), .RN(n6), .Q(rx_data[3]) );
  DFFR_X1 rx_data_reg_2_ ( .D(n47), .CK(clk), .RN(n6), .Q(rx_data[2]) );
  DFFR_X1 rx_data_reg_1_ ( .D(n46), .CK(clk), .RN(rst_n), .Q(rx_data[1]) );
  DFFR_X1 rx_data_reg_0_ ( .D(n45), .CK(clk), .RN(rst_n), .Q(rx_data[0]) );
  DFFR_X1 rx_error_reg ( .D(N23), .CK(clk), .RN(n6), .Q(rx_error) );
  DFFR_X2 rx_valid_reg ( .D(N22), .CK(clk), .RN(rst_n), .Q(rx_valid) );
  MUX2_X1 U3 ( .A(net608), .B(rx_data[2]), .S(n18), .Z(n47) );
  MUX2_X1 U4 ( .A(rx_link_in[8]), .B(rx_data[4]), .S(n18), .Z(n49) );
  MUX2_X1 U5 ( .A(n1), .B(rx_data[7]), .S(n18), .Z(n52) );
  MUX2_X1 U6 ( .A(rx_link_in[13]), .B(rx_data[9]), .S(n18), .Z(n54) );
  MUX2_X1 U7 ( .A(rx_link_in[14]), .B(rx_data[10]), .S(n18), .Z(n55) );
  NOR2_X1 U8 ( .A1(n40), .A2(n18), .ZN(N22) );
  BUF_X1 U9 ( .A(n18), .Z(net598) );
  NAND4_X1 U10 ( .A1(n41), .A2(n44), .A3(n43), .A4(n42), .ZN(n40) );
  NAND2_X1 U11 ( .A1(state[0]), .A2(n3), .ZN(n18) );
  BUF_X1 U12 ( .A(n18), .Z(net596) );
  XNOR2_X1 U13 ( .A(calc_parity[0]), .B(rx_link_in[0]), .ZN(n41) );
  AND4_X1 U14 ( .A1(n41), .A2(n44), .A3(n43), .A4(n42), .ZN(net757) );
  XNOR2_X1 U15 ( .A(calc_parity[3]), .B(rx_link_in[3]), .ZN(n44) );
  XNOR2_X1 U16 ( .A(rx_link_in[2]), .B(calc_parity[2]), .ZN(n43) );
  XNOR2_X1 U17 ( .A(rx_link_in[1]), .B(calc_parity[1]), .ZN(n42) );
  NOR3_X1 U18 ( .A1(n17), .A2(state[1]), .A3(state[0]), .ZN(next_state_0_) );
  NAND4_X1 U19 ( .A1(n30), .A2(n17), .A3(n4), .A4(n3), .ZN(n16) );
  OR3_X1 U20 ( .A1(net608), .A2(rx_link_in[8]), .A3(rx_link_in[0]), .ZN(n35)
         );
  NAND3_X1 U21 ( .A1(rx_link_in[3]), .A2(rx_link_in[2]), .A3(rx_link_in[4]), 
        .ZN(n34) );
  NOR3_X1 U22 ( .A1(rx_link_in[1]), .A2(rx_link_in[3]), .A3(rx_link_in[2]), 
        .ZN(n38) );
  AND3_X1 U23 ( .A1(rx_link_in[1]), .A2(rx_link_in[13]), .A3(rx_link_in[14]), 
        .ZN(n31) );
  CLKBUF_X1 U24 ( .A(rx_link_in[11]), .Z(n1) );
  INV_X1 U25 ( .A(n15), .ZN(net764) );
  INV_X1 U26 ( .A(n16), .ZN(n2) );
  BUF_X1 U27 ( .A(rst_n), .Z(n6) );
  NOR3_X1 U28 ( .A1(n35), .A2(n1), .A3(rx_link_in[10]), .ZN(n36) );
  NAND4_X1 U29 ( .A1(n36), .A2(n37), .A3(n38), .A4(n39), .ZN(n30) );
  NOR3_X1 U30 ( .A1(rx_link_in[12]), .A2(rx_link_in[14]), .A3(rx_link_in[13]), 
        .ZN(n37) );
  NAND3_X1 U31 ( .A1(n31), .A2(n32), .A3(n33), .ZN(n17) );
  NOR4_X1 U32 ( .A1(n34), .A2(n10), .A3(n14), .A4(n12), .ZN(n33) );
  NOR4_X1 U33 ( .A1(n35), .A2(n9), .A3(n8), .A4(n7), .ZN(n32) );
  OAI21_X1 U34 ( .B1(n14), .B2(net596), .A(n20), .ZN(n46) );
  NAND2_X1 U35 ( .A1(rx_data[1]), .A2(net596), .ZN(n20) );
  OAI21_X1 U36 ( .B1(n7), .B2(net598), .A(n27), .ZN(n53) );
  NAND2_X1 U37 ( .A1(rx_data[8]), .A2(net596), .ZN(n27) );
  OAI21_X1 U38 ( .B1(n12), .B2(net598), .A(n220), .ZN(n48) );
  NAND2_X1 U39 ( .A1(rx_data[3]), .A2(net596), .ZN(n220) );
  OAI21_X1 U40 ( .B1(n9), .B2(net598), .A(n25), .ZN(n51) );
  NAND2_X1 U41 ( .A1(rx_data[6]), .A2(net596), .ZN(n25) );
  OAI21_X1 U42 ( .B1(n10), .B2(net598), .A(n24), .ZN(n50) );
  NAND2_X1 U43 ( .A1(rx_data[5]), .A2(net596), .ZN(n24) );
  OAI21_X1 U44 ( .B1(n15), .B2(net598), .A(n19), .ZN(n45) );
  INV_X1 U45 ( .A(rx_link_in[4]), .ZN(n15) );
  NAND2_X1 U46 ( .A1(rx_data[0]), .A2(net596), .ZN(n19) );
  INV_X1 U47 ( .A(rx_link_in[12]), .ZN(n7) );
  INV_X1 U48 ( .A(rx_link_in[7]), .ZN(n12) );
  INV_X1 U49 ( .A(n1), .ZN(n8) );
  INV_X1 U50 ( .A(rx_link_in[10]), .ZN(n9) );
  INV_X1 U51 ( .A(rx_link_in[9]), .ZN(n10) );
  CLKBUF_X1 U52 ( .A(rx_link_in[5]), .Z(n5) );
  CLKBUF_X1 U53 ( .A(rx_link_in[6]), .Z(net608) );
  INV_X1 U54 ( .A(n5), .ZN(n14) );
  NOR4_X1 U55 ( .A1(rx_link_in[9]), .A2(rx_link_in[7]), .A3(n5), .A4(net764), 
        .ZN(n39) );
  OAI21_X1 U56 ( .B1(net757), .B2(net598), .A(n16), .ZN(N23) );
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

