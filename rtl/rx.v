//==============================================================================
// Module  : rx
// Purpose : Receiver. Detects header, captures one payload word, checks parity.
//
// FSM:
//   RX_IDLE    : monitor rx_link_in
//                  word == 15'h7EBE            -> RX_PAYLOAD
//                  word == 15'h0000            -> stay in RX_IDLE
//                  otherwise (bad header)      -> RX_SKIP, rx_error pulses
//   RX_PAYLOAD : exactly one cycle; capture word, compute syndrome
//                  syndrome == 0 -> rx_valid pulses
//                  syndrome != 0 -> rx_error pulses
//                  then -> RX_IDLE (always)
//   RX_SKIP    : discard one word (payload of a bad header), no flags,
//                then -> RX_IDLE (always)
//
// Outputs: rx_valid / rx_error are registered one-cycle pulses, asserted the
//          cycle after the word they describe. rx_data is captured from every
//          payload word (qualified by rx_valid) and holds until the next one.
// Reset  : asynchronous, active low.
//==============================================================================
module rx (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [14:0] rx_link_in,
    output reg  [10:0] rx_data,
    output reg         rx_valid,
    output reg         rx_error
);
    localparam [1:0] RX_IDLE    = 2'd0,
                     RX_PAYLOAD = 2'd1,
                     RX_SKIP    = 2'd2;

    localparam [14:0] HDR_WORD  = 15'h7EBE;

    reg  [1:0] state, next_state;

    // Syndrome check on the incoming word
    wire [3:0] calc_parity;
    wire [3:0] syndrome;
    wire       word_err;

    parity_gen u_parity_gen (
        .data   (rx_link_in[14:4]),
        .parity (calc_parity)
    );

    assign syndrome = calc_parity ^ rx_link_in[3:0];
    assign word_err = |syndrome;

    wire is_header = (rx_link_in == HDR_WORD);
    wire is_idle   = (rx_link_in == 15'h0000);

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            RX_IDLE: begin
                if (is_header)      next_state = RX_PAYLOAD;
                else if (is_idle)   next_state = RX_IDLE;
                else                next_state = RX_SKIP;
            end
            RX_PAYLOAD :            next_state = RX_IDLE;
            RX_SKIP    :            next_state = RX_IDLE;
            default    :            next_state = RX_IDLE;
        endcase
    end

    // State register + registered outputs
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= RX_IDLE;
            rx_data  <= 11'd0;
            rx_valid <= 1'b0;
            rx_error <= 1'b0;
        end else begin
            state    <= next_state;
            rx_valid <= 1'b0;                  // pulses by default
            rx_error <= 1'b0;

            case (state)
                RX_IDLE: begin
                    if (!is_header && !is_idle)
                        rx_error <= 1'b1;      // bad header
                end
                RX_PAYLOAD: begin
                    rx_data <= rx_link_in[14:4];
                    if (word_err) rx_error <= 1'b1;
                    else          rx_valid <= 1'b1;
                end
                default: ;                     // RX_SKIP: discard
            endcase
        end
    end
endmodule
