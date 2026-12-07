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

    initial begin
        for (int i = 0; i < 32; i++) begin
            regs[i] = 32'b0;
        end

        //testing
        regs[2] = 32'd2;
    end

    logic [31:0] reg1;
    assign reg1 = regs[1];
    logic [31:0] reg7;
    assign reg7 = regs[7];
    logic [31:0] reg4;
    assign reg4 = regs[4];

    // write input value to destination register
    always_ff @(negedge clk) begin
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
