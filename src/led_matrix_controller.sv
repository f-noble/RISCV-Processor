// displays a binary image to a 64 pixel ws2812b LED matrix
// when set_display is set to 1, stores the 64-bit value in input_bitmap,
// then is_displaying is set to true and the stored value is displayed
// when the display is finished, is_displaying is set to false
// output_bitmap holds the latest displayed or currently displaying value


module led_matrix_controller (
    input logic clk,
    input logic set_display, // set 1 to start displaying frame
    input logic [63:0] input_bitmap, // one channel of led matrix

    output logic is_displaying, // true until finished displaying
    output logic [63:0] output_bitmap // currently displaying value
);

endmodule
