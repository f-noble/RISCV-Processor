`include "memory.sv"
`include "registers.sv"
`include "alu.sv"
`include "immed_gen.sv"

module top (
    input logic clk,
    output logic LED,
    output logic RGB_R,
    output logic RGB_G,
    output logic RGB_B,
    output logic _48b
);

    parameter DECODE = 2'd0;
    // parameter STATE_1 = 2'd1;
    parameter WRITE_MEM = 2'd2;
    parameter WRITE_BACK = 2'd3;

    parameter LUI_U_TYPE_OPCODE = 5'b01101;
    parameter AUIPC_U_TYPE_OPCODE = 5'b00101;
    parameter S_TYPE_OPCODE = 5'b01000;
    parameter B_TYPE_OPCODE = 5'b11000;
    parameter LOAD_I_TYPE_OPCODE = 5'b00000;
    parameter ALU_I_TYPE_OPCODE = 5'b00100;
    parameter J_TYPE_OPCODE = 5'b11011;
    parameter JALR_I_TYPE_OPCODE = 5'b11001;

    // current state values
    logic [1:0] state = DECODE;
    logic [1:0] next_state;
    logic [31:0] program_counter = {20'd1, 12'd0};
    logic [31:0] next_instruction;
    logic [31:0] current_instruction;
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
    logic write_register;
    logic write_mem;
    
    // choosing inputs and outputs
   
    logic [31:0] alu_op1;
    logic [31:0] alu_op2;
    logic [31:0] dest_reg_value;
    logic [31:0] mem_out;

    logic [31:0] immed_value;

    logic clk_out;
    assign clk_out = clk; // to test in testbench without PLL
    
    // choose next state
    always_comb begin
        case (state)
            DECODE: next_state = WRITE_MEM;
            // STATE_1: next_state = WRITE_MEM;
            WRITE_MEM: next_state = WRITE_BACK;
            WRITE_BACK: next_state = DECODE;
            default: next_state = 2'bX;
        endcase
    end

    // set write_mem and write_register when writing is desired
    always_comb begin
        if (state == WRITE_MEM && opcode == S_TYPE_OPCODE) begin
            write_mem = 1;
        end
        else begin
            write_mem = 0;
        end

        if (state == WRITE_BACK && opcode != S_TYPE_OPCODE && opcode != B_TYPE_OPCODE) begin
            write_register = 1;
        end
        else begin
            write_register = 0;
        end
    end

    // assign alu_operand 1
    always_comb begin
        case (opcode)
            LUI_U_TYPE_OPCODE: begin
                alu_op1 = 32'b0; // add zero to upper immediate
            end
            J_TYPE_OPCODE,
            AUIPC_U_TYPE_OPCODE: begin
                alu_op1 = program_counter; // add to upper immediate or jump and link
            end
            default: begin
                alu_op1 = rs1v;
            end
        endcase
    end

    // assign alu_operand 2
    always_comb begin
        case (opcode)
            S_TYPE_OPCODE,
            JALR_I_TYPE_OPCODE,
            J_TYPE_OPCODE,
            LUI_U_TYPE_OPCODE,
            AUIPC_U_TYPE_OPCODE,
            ALU_I_TYPE_OPCODE,
            LOAD_I_TYPE_OPCODE: begin
                alu_op2 = immed_value; //read memory
            end
            default: begin
                alu_op2 = rs2v;
            end
        endcase
    end

    // assign destination register input value
    always_comb begin
        case (opcode)
            LOAD_I_TYPE_OPCODE: begin
                dest_reg_value = mem_out; //read memory
            end
            JALR_I_TYPE_OPCODE,
            J_TYPE_OPCODE: begin
                dest_reg_value = next_instruction;
            end
            default: begin
                dest_reg_value = alu_out;
            end
        endcase
    end

    always_ff @(posedge clk_out) begin
        case (state)
            DECODE: begin
            end
            // STATE_1: begin
            // end
            WRITE_MEM: begin
            end
            // switch program counter depending on instruction
            WRITE_BACK: begin
                case (opcode)
                    J_TYPE_OPCODE: begin
                        program_counter <= alu_out;
                    end
                    JALR_I_TYPE_OPCODE: begin
                        program_counter <= {alu_out[31:1], 1'b0};
                    end
                    B_TYPE_OPCODE: begin
                        if (alu_out[0] ^ funct3[0]) begin
                            program_counter <= program_counter + immed_value;
                        end
                        else begin
                            program_counter <= next_instruction;
                        end
                    end
                    default: begin
                        program_counter <= next_instruction;
                    end
                endcase
            end
            default: begin
                program_counter <= 32'dX;
            end
        endcase
    end

    always_ff @(posedge clk_out) begin
        state <= next_state;
    end

    immed_gen immed_gen (
        .current_instruction    (current_instruction[31:2]),
        .immediate_value(immed_value)
    );        

    registers registers (
        .clk        (clk_out),
        .rs1        (rs1),
        .rs2        (rs2),
        .rd         (rd),
        .rdv        (dest_reg_value),
        .wren       (write_register),
        .rs1v       (rs1v),
        .rs2v       (rs2v)
    );

    memory #(
        .IMEM_INIT_FILE_PREFIX   ("../test/matrix_test"),
        .DMEM_INIT_FILE_PREFIX   ("")
    ) mem (
        .clk            (clk_out),
        .funct3         (funct3),
        .dmem_wren      (write_mem),
        .dmem_address   (alu_out),
        .dmem_data_in   (rs2v),
        .imem_address   (program_counter),
        .imem_data_out  (current_instruction),
        .dmem_data_out  (mem_out),
        .reset          (),
        .led            (LED),
        .red            (RGB_R),
        .green          (RGB_G),
        .blue           (RGB_B),
        ._48b           (_48b)
    );

    alu alu (
        .op1            (alu_op1),
        .op2            (alu_op2),
        .funct3         (funct3),
        .funct7_bit     (funct7[5]),
        .opcode         (opcode),
        .alu_out        (alu_out)
    );

    // A 3MHz PLL generator. Surprisingly not needed after adding LED matrix

    // SB_PLL40_CORE #(
    //     .FEEDBACK_PATH  ("SIMPLE"),
    //     .DIVR           (4'd0),     // Divide by DIVR + 1
    //     .DIVF           (7'd0),     // Multiply by DIVF + 1
    //     .DIVQ           (3'd2),     // Divide by 2 ^ DIVQ
    //     .FILTER_RANGE   (3'd1)
    // ) u9 (
    //     .REFERENCECLK   (clk),
    //     .PLLOUTCORE     (clk_out),
    //     .BYPASS         (1'b0),
    //     .RESETB         (1'b1)
    // );

    assign funct3 = current_instruction[14:12];
    assign funct7 = current_instruction[31:25];
    assign opcode = current_instruction[6:2];
    assign rd = current_instruction[11:7];
    assign rs1 = current_instruction[19:15];
    assign rs2 = current_instruction[24:20];
    assign next_instruction = program_counter + 32'd4;
endmodule
