// immediate generator

module immed_gen (
    input logic [31:2] current_instruction,
    output logic [31:0] immediate_value
);

    localparam S_TYPE_OPCODE = 5'b01000;
    localparam B_TYPE_OPCODE = 5'b11000;
    localparam JALR_I_TYPE_OPCODE = 5'b11001;
    localparam LOAD_I_TYPE_OPCODE = 5'b00000;
    localparam REGISTER_I_TYPE_OPCODE = 5'b00100;
    localparam LUI_U_TYPE_OPCODE = 5'b01101;
    localparam AUIPC_U_TYPE_OPCODE = 5'b00101;
    localparam J_TYPE_OPCODE = 5'b11011;

    logic [4:0] opcode;
    logic [11:0] bits_31_20;
    logic[7:0] bits_19_12;
    logic bit_11;
    logic [5:0] bits_10_5;
    logic [3:0] bits_4_1;
    logic bit_0;

    
    assign opcode = current_instruction[6:2]; // last 2 bits are always 1

    
    // setting bits based on operation type
    always_comb begin
        case (opcode)
            S_TYPE_OPCODE: begin
                bits_31_20 = {12{current_instruction[31]}}; 
                bits_19_12 = {8{current_instruction[31]}};
                bit_11 = {current_instruction[31]};
                bits_10_5 = current_instruction[30:25];
                bits_4_1 = current_instruction[11:8];
                bit_0 = current_instruction[7];
            end                   
            B_TYPE_OPCODE: begin
                bits_31_20 = {12{current_instruction[31]}}; 
                bits_19_12 = {8{current_instruction[31]}};
                bit_11 = current_instruction[7];
                bits_10_5 = current_instruction[30:25];
                bits_4_1 = current_instruction[11:8];
                bit_0 = 0;
            end
            JALR_I_TYPE_OPCODE,
            LOAD_I_TYPE_OPCODE,
            REGISTER_I_TYPE_OPCODE: begin
                bits_31_20 = {12{current_instruction[31]}};
                bits_19_12 = {8{current_instruction[31]}};
                bit_11 = current_instruction[31];
                bits_10_5 = current_instruction[30:25];
                bits_4_1 = current_instruction[24:21];
                bit_0 = current_instruction[20];
            end
            LUI_U_TYPE_OPCODE,
            AUIPC_U_TYPE_OPCODE: begin
                bits_31_20 = current_instruction[31:20];
                bits_19_12 = current_instruction[19:12];
                bit_11 = 1'b0;
                bits_10_5 = 6'b0;
                bits_4_1 = 4'b0;
                bit_0 = 1'b0;
            end
            J_TYPE_OPCODE: begin
                bits_31_20 = {12{current_instruction[31]}};
                bits_19_12 = current_instruction[19:12];
                bit_11 = current_instruction[20];
                bits_10_5 = current_instruction[30:25];
                bits_4_1 = current_instruction[24:21];
                bit_0 = 1'b0;
            end
            default begin // environment, register, other
                bits_31_20 = 12'b0;
                bits_19_12 = 8'b0;
                bit_11 = 1'b0;
                bits_10_5 = 6'b0;
                bits_4_1 = 4'b0;
                bit_0 = 1'b0;
            end
        endcase
    end

    assign immediate_value = {bits_31_20, bits_19_12, bit_11, bits_10_5, bits_4_1, bit_0};


endmodule
