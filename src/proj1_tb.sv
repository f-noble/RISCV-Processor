`timescale 10ns/10ns
`include "top.sv"

module proj1_tb;

    logic clk = 0;
    logic LED, RGB_R, RGB_G, RGB_B, _48b;


    top u0 (
        .clk            (clk), 
        .LED            (LED), 
        .RGB_R          (RGB_R), 
        .RGB_G          (RGB_G), 
        .RGB_B          (RGB_B),
        ._48b           (_48b)
    );

    initial begin
        $dumpfile("proj1.vcd");
        $dumpvars(0, proj1_tb);
        #100000
        $finish;
    end

    always begin
        #4
        clk = ~clk;
    end

endmodule

