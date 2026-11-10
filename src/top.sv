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
    logic [3:0] next_state = 0;
    logic [31:0] program_counter = {20'd1, 12'd0};

    // binary instructions
    logic program_counter_select = 0;

    always_comb begin
        case (state)
            STATE_0: next_state = STATE_1;
            STATE_1: next_state = STATE_2;
            STATE_2: next_state = WRITE_BACK;
            WRITE_BACK: next_state = STATE_0;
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
        if (program_counter_select) begin
            // jump
        end
        else begin
            program_counter = program_counter + 32'd4;
        end
    end

    always_ff @(posedge clk) begin
        state <= next_state;
    end

endmodule
