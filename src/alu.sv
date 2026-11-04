// arithmetic logic unit

module alu (
    input logic [31:0] op1, // operands
    input logic [31:0] op2,
    input logic [2:0] funct3, // define operation (instruction[14:12])
    input logic funct7_bit, // only 1 bit (instruction[30]) is used in base isa
    output logic [31:0] alu_out // result of operation
);

    always_comb begin
        case ({funct7_bit,funct3})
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
                alu_out = op1 >>> op2[4:0];
            4'b0110: // or
                alu_out = op1 | op2;
            4'b0111: // and
                alu_out = op1 & op2;
            default: // funct7 set to 1
                alu_out = 32'bX;
        endcase
    end
    
endmodule
