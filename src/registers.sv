// Register File
// x0 is always 0 even after being written to
// x1-x31 are 32-bit binary registers

module registers #(
    parameter PWM_INTERVAL = 1200       // CLK frequency is 12MHz, so 1,200 cycles is 100us
)(
    input logic clk,
    input logic [4:0]   rs1, // source registers
    input logic [4:0]   rs2,
    input logic [4:0]   rd, // destination register
    input logic [31:0]  rdv, // value to write to rd
    input logic         wren, // enable write to rd
    
    output logic [31:0] rs1v, // values held in source registers
    output logic [31:0] rs2v,
);

    // Declare PWM generator counter variable
    logic [$clog2(PWM_INTERVAL) - 1:0] pwm_count = 0;

    // Implement counter for timing transition in PWM output signal
    always_ff @(posedge clk) begin
        if (pwm_count == PWM_INTERVAL - 1) begin
            pwm_count <= 0;
        end
        else begin
            pwm_count <= pwm_count + 1;
        end
    end

    // Generate PWM output signal
    assign pwm_out = (pwm_count > pwm_value) ? 1'b0 : 1'b1;

endmodule
