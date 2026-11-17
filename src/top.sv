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
    } state_values;

    parameter S_TYPE_OPCODE = 5'b01000;
    parameter B_TYPE_OPCODE = 5'b11000;

    // current state values
    logic [3:0] state = 0;
    logic [3:0] next_state = 0;
    logic [31:0] program_counter = {20'd1, 12'd0};
    logic [31:0] current_instruction = 0;
    logic [31:0] alu_out;
    logic [31:0] rs1v;
    logic [31:0] rs2v;

    // instruction slices
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;
    logic [2:0] funct3;
    logic [6:0] funct7;
    logic [4:0] opcode;

    // binary instructions
    logic program_counter_select = 0;
    logic write_alu = 0;
    logic write_register;
    logic write_mem = 0;
    
    // logic [31:0] prepare for next thing;

    always_comb begin
        case (state)
            STATE_0: next_state = STATE_1;
            STATE_1: next_state = STATE_2;
            STATE_2: next_state = WRITE_BACK;
            WRITE_BACK: next_state = STATE_0;
        endcase
    end

    always_comb begin
        if (state == WRITE_BACK && opcode != S_TYPE_OPCODE && opcode != B_TYPE_OPCODE) begin
            write_alu = 1;
            // "prepare for next thing" = value;
        end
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
                program_counter = program_counter + 32'd4;
            end
        endcase
    end

    always_ff @(posedge clk) begin
        state <= next_state;
    end

    registers registers (
        .clk        (clk),
        .rs1        (rs1),
        .rs2        (rs2),
        .rd         (rd),
        .rdv        (alu_out),
        .wren       (write_register),
        .rs1v       (rs1v),
        .rs2v       (rs2v)
    );

    memory mem (
        .clk            (clk),
        .funct3         (),
        .dmem_wren      (),
        .demem_address  (),
        .dmem_data_in   (),
        .imem_address   (program_counter),
        .imem_data_out  (current_instruction),
        .dmem_data_out  (),
        .reset          ()
    );

    alu alu (
        .op1            (rs1v),
        .op2            (rs2v),
        .funct3         (funct3),
        .funct7_bit     (funct7[5]),
        .alu_out        (alu_out)
    );

    assign funct3 = current_instruction[14:12];
    assign funct7 = current_instruction[31:25];
    assign opcode = current_instruction[6:2];
    assign rd = current_instruction[11:7];
    assign rs1 = current_instruction[19:15];
    assign rs2 = current_instruction[24:20];
endmodule
