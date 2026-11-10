`include "memory.sv"
`include "registers.sv"
`include "alu.sv"

module top (
    input logic clk
);

    typedef enum {
        STATE_0 = 0,
        STATE_1 = 1,
        STATE_2 = 2,
        WRITE_BACK = 3
    } state;

    logic [3:0] state = 0;
    logic [3:0] nextState = 0;
    logic [8:0] programCounter = 0;

    logic programCounterSelect = 0;

    always_comb begin
        case (state)
            STATE_0: nextState = STATE_1;
            STATE_1: nextState = STATE_2;
            STATE_2: nextState = WRITE_BACK;
            WRITE_BACK: nextState = STATE_0;
        endcase
    end

    always_comb begin
    end

    always_ff @(posedge clk) begin
        case (state)
            STATE_0: begin
            end
            STATE_1: begin
            end
            STATE_2: begin
            end
            WRITE_BACK: begin
            end
        endcase
    end

    always_ff @(posedge clk) begin
        if (programCounterSelect) begin
            // jump
        end
        else begin
            programCounter = programCounter + 32'd4;
        end
    end

    always_ff @(posedge clk) begin
        state <= nextState;
    end

endmodule
