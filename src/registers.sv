// register file
// x0 is always 0 even after being written to
// x1-x31 are 32-bit binary registers

module registers (
    input logic clk,
    input logic [4:0]   rs1, // source registers
    input logic [4:0]   rs2,
    input logic [4:0]   rd, // destination register
    input logic [31:0]  rdv, // value to write to rd
    input logic         wren, // enable write to rd
    
    output logic [31:0] rs1v, // values held in source registers
    output logic [31:0] rs2v
);

    logic [31:0] regs [31:0];

    // initialize 32 reigsters to 0
    initial begin
        for (int i = 0; i < 32; i++) begin
            regs[i] = 32'b0;
        end

        //testing
        // regs[2] = 32'd2;
    end

    //for visualizing during testing
    /*
    logic [31:0] reg1;
    assign reg1 = regs[1];
    logic [31:0] reg2;
    assign reg2 = regs[2];
    logic [31:0] reg3;
    assign reg3 = regs[3];
    logic [31:0] reg4;
    assign reg4 = regs[4];
    logic [31:0] reg5;
    assign reg5 = regs[5];
    logic [31:0] reg6;
    assign reg6 = regs[6];
    logic [31:0] reg7;
    assign reg7 = regs[7];
    logic [31:0] reg8;
    assign reg8 = regs[8];
    logic [31:0] reg9;
    assign reg9 = regs[9];
    logic [31:0] reg10;
    assign reg10 = regs[10];
    logic [31:0] reg11;
    assign reg11 = regs[11];
    logic [31:0] reg12;
    assign reg12 = regs[12];
    logic [31:0] reg13;
    assign reg13 = regs[13];
    logic [31:0] reg14;
    assign reg14 = regs[14];
    logic [31:0] reg15;
    assign reg15 = regs[15];
    logic [31:0] reg16;
    assign reg16 = regs[16];
    logic [31:0] reg17;
    assign reg17 = regs[17];
    logic [31:0] reg18;
    assign reg18 = regs[18];
    logic [31:0] reg19;
    assign reg19 = regs[19];
    logic [31:0] reg20;
    assign reg20 = regs[20];
    logic [31:0] reg21;
    assign reg21 = regs[21];
    logic [31:0] reg22;
    assign reg22 = regs[22];
    logic [31:0] reg23;
    assign reg23 = regs[23];
    */

    // write input value to destination register
    always_ff @(posedge clk) begin
        if (wren && rd != 0) begin
            regs[rd] <= rdv;
        end
    end

    // set values to be read from source registers
    always_comb begin
        rs1v = regs[rs1];
        rs2v = regs[rs2];
    end


endmodule
