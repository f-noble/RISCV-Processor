`default_nettype none
`include "ws2812b.sv"
`include "controller.sv"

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
    output logic [63:0] output_bitmap, // currently displaying value
    output logic _48b // send this signal to GPIO _48b
        // connect _45a to the inverse of this if voltage level issues
);


    logic [63:0] display_buffer = 64'b0;


    // for shift register to serial driver input
    logic [7:0] green_output;
    logic [7:0] blue_output;
    logic [7:0] red_output;
    logic [5:0] pixel;

    
    logic ready_to_display;
    logic done_displaying;
    logic currently_displaying = 1'b0;

    logic [23:0] shift_reg = 24'd0;
    logic load_sreg;
    logic transmit_pixel;
    logic shift;
    logic ws2812b_out;
    

    // set value to be passed to shift register
    assign green_output = { 8{display_buffer[pixel]} };
    assign blue_output = 8'b0;
    assign red_output = 8'b0;
    
    
    // Instance the WS2812B output driver
    ws2812b u4 (
        .clk            (clk), 
        .serial_in      (shift_reg[23]), 
        .transmit       (transmit_pixel), 
        .ws2812b_out    (ws2812b_out), 
        .shift          (shift)
    );

    // Instance the controller
    controller u5 (
        .clk              (clk),
        .start_displaying (currently_displaying),
        .load_sreg        (load_sreg), 
        .transmit_pixel   (transmit_pixel),
        .ready_to_display (ready_to_display),
        .done_displaying  (done_displaying),
        .pixel            (pixel)
    );


    
    // set state to currently displaying when requested until finished
    always_ff @(negedge clk) begin
        if (set_display && ready_to_display) begin
            currently_displaying <= 1'b1;
            display_buffer <= input_bitmap;
        end
        else if (done_displaying) begin
            currently_displaying <= 1'b0;
        end
    end

    // pass zeros to display if not displaying
    always_comb begin
        if (currently_displaying) begin
            _48b = ws2812b_out;
            //_v5a = ~ws2812b_out; // if voltage level issues
        end
        else begin
            _48b = 1'b0;
            // _45a = 1'b1;
        end
    end
    
    
    always_ff @(posedge clk) begin // pass matrix color assignments from memory to shift register when requested by controller
        if (load_sreg) begin // Only shows 3 MSB of colors to reduce brightness
            shift_reg <= { 5'd0, green_output[7:5], 5'd0, red_output[7:5], 5'd0, blue_output[7:5] };
        end
        else if (shift) begin // shift to next bit when requested by driver
            shift_reg <= { shift_reg[22:0], 1'b0 };
        end
    end


    assign is_displaying = currently_displaying;
    assign output_bitmap = display_buffer;

endmodule
