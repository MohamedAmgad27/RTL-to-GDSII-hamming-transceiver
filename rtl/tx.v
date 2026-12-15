//==============================================================================
// Module  : tx
// Purpose : Transmitter. Fixed 2-word frame: HDR word, then PAYLOAD word.
//
// FSM (Moore, outputs registered and loaded from next_state):
//   TX_IDLE    : tx_link_out = 15'h0000, tx_busy = 0
//   TX_HDR     : tx_link_out = HDR_WORD (15'h7EBE), tx_busy = 1
//   TX_PAYLOAD : tx_link_out = {data_reg, parity(data_reg)}, tx_busy = 1
//
// Transitions:
//   TX_IDLE    --tx_start=1--> TX_HDR      (data_reg <= tx_data)
//   TX_HDR     --always-----> TX_PAYLOAD
//   TX_PAYLOAD --tx_start=1--> TX_HDR      (data_reg <= tx_data, back-to-back)
//   TX_PAYLOAD --tx_start=0--> TX_IDLE
//
// Timing : tx_start sampled at edge N  ->  header on link in cycle N+1,
//          payload on link in cycle N+2, tx_busy high in both cycles.
// Reset  : asynchronous, active low.
//==============================================================================
module tx (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        tx_start,
    input  wire [10:0] tx_data,
    output reg         tx_busy,
    output reg  [14:0] tx_link_out
);
    // State encoding
    localparam [1:0] TX_IDLE    = 2'd0,
                     TX_HDR     = 2'd1,
                     TX_PAYLOAD = 2'd2;

    // Header word = {11'h7EB, parity(11'h7EB)} = {11'h7EB, 4'hE}
    localparam [10:0] HDR_DATA = 11'h7EB;
    localparam [14:0] HDR_WORD = 15'h7EBE;

    reg  [1:0]  state, next_state;
    reg  [10:0] data_reg;
    wire [3:0]  data_parity;

    parity_gen u_parity_gen (
        .data   (data_reg),
        .parity (data_parity)
    );

    // Next-state logic (combinational)
    always @(*) begin
        next_state = state;                    // default: hold
        case (state)
            TX_IDLE    : if (tx_start) next_state = TX_HDR;
            TX_HDR     :               next_state = TX_PAYLOAD;
            TX_PAYLOAD : if (tx_start) next_state = TX_HDR;
                         else          next_state = TX_IDLE;
            default    :               next_state = TX_IDLE;
        endcase
    end

    // State register + data latch + registered outputs
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= TX_IDLE;
            data_reg    <= 11'd0;
            tx_busy     <= 1'b0;
            tx_link_out <= 15'h0000;
        end else begin
            state <= next_state;

            // Latch new payload whenever a new frame starts
            if (next_state == TX_HDR)
                data_reg <= tx_data;

            // Outputs registered, selected by next_state
            case (next_state)
                TX_HDR: begin
                    tx_busy     <= 1'b1;
                    tx_link_out <= HDR_WORD;
                end
                TX_PAYLOAD: begin
                    tx_busy     <= 1'b1;
                    tx_link_out <= {data_reg, data_parity};
                end
                default: begin                 // TX_IDLE
                    tx_busy     <= 1'b0;
                    tx_link_out <= 15'h0000;
                end
            endcase
        end
    end
endmodule
