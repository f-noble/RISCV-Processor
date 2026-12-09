// arithmetic logic unit

module alu (
    input logic [31:0] op1, // operands
    input logic [31:0] op2,
    input logic [2:0] funct3, // define operation (instruction[14:12])
    input logic funct7_bit, // only 1 bit (instruction[30]) is used in base isa
    input logic [4:0] opcode,
    output logic [31:0] alu_out // result of operation
);

    localparam R_TYPE_OPCODE = 5'b01100;
    localparam ALU_I_TYPE_OPCODE = 5'b00100;
    localparam B_TYPE_OPCODE = 5'b11000;

    logic actual_funct_7;
    logic [2:0] actual_funct_3;

    always_comb begin
        // choose funct_3 and funct_7 according to the desired operations
        if(opcode == R_TYPE_OPCODE || opcode == ALU_I_TYPE_OPCODE) begin
            actual_funct_3 = funct3;
            if((funct3 == 3'b000 && opcode == R_TYPE_OPCODE) || funct3 == 3'b101) begin
                actual_funct_7 = funct7_bit;
            end
            else begin
                actual_funct_7 = 1'b0; // ignore immediate using funct3 bit
            end
        end
        // specify funct_3 and funct_7 for branch type instructions
        else if (opcode == B_TYPE_OPCODE) begin
            case (funct3)
                3'b000,
                3'b001: begin // branch if equal or not
                    actual_funct_3 = 3'b111;
                    actual_funct_7 = 1'b1;
                end
                3'b100,
                3'b101: begin // branch if less than or not
                    actual_funct_3 = 3'b010;
                    actual_funct_7 = 1'b0;
                end
                3'b110,
                3'b111: begin // branch if less than or not unsigned
                    actual_funct_3 = 3'b011;
                    actual_funct_7 = 1'b0;
                end
                default: begin
                    actual_funct_3 = 3'bX;
                    actual_funct_7 = 1'bX;
                end
            endcase
        end
        // use as available adder
        else begin
            actual_funct_3 = 3'b000;
            actual_funct_7 = 1'b0;
        end
        
    end

    always_comb begin
        case ({actual_funct_7,actual_funct_3})
            4'b0000: // add
                alu_out = op1 + op2;
            4'b1000: // subtract
                alu_out = op1 - op2;
            4'b0001: // shift op1 left logical by 5 lsb of op2
                alu_out = op1 << op2[4:0];
            4'b0010: // set to 1 if signed op1 is less than signed op2, else 0
                alu_out = $signed(op1) < $signed(op2) ? 32'b1 : 32'b0;
            4'b0011: // set less than unsigned -- compare op1, op2 as unsigned
                alu_out = $unsigned(op1) < $unsigned(op2) ? 32'b1 : 32'b0;
            4'b0100: // xor
                alu_out = op1 ^ op2;
            4'b0101: // shift right logical
                alu_out = op1 >> op2[4:0];
            4'b1101: // shift op1 right arithmetic (copy op1[31]) by 5 lsb of op2
                alu_out = $signed(op1) >>> op2[4:0];
            4'b0110: // or
                alu_out = op1 | op2;
            4'b0111: // and
                alu_out = op1 & op2;
            4'b1111: // arbitrary, if branch and equals
                alu_out = (op1 == op2)? 32'b1 : 32'b0;
            default: // funct7 set to 1
                alu_out = 32'bX;
        endcase
    end
    
endmodule
