// orchestrates loading pixels to shift register for the current frame, and tells driver when to transmit loaded pixels
module controller (
    input logic clk,
    input logic start_displaying,
    output logic load_sreg, // asserted for a clock cycle when the next pixel value should be transmitted
    output logic transmit_pixel, // asserted for TRANSMIT_CYCLES cycles to instruct the driver to request and transmit the pixel rgb value from the shift register to the matrix
    output logic ready_to_display,
    output logic done_displaying,
    output logic [5:0] pixel // index of current pixel to send
);

    localparam TRANSMIT_FRAME       = 1'b0;
    localparam IDLE                 = 1'b1;

    localparam [2:0] READ_CH_VALS   = 3'b001;
    localparam [2:0] LOAD_SREG      = 3'b010;
    localparam [2:0] TRANSMIT_PIXEL = 3'b100;

    localparam [8:0] TRANSMIT_CYCLES    = 9'd360;       // = 24 bits / pixel x 15 cycles / bit

    logic state = IDLE;
    logic next_state;
    logic finished_displaying = 1'b1;

    logic [2:0] transmit_phase = READ_CH_VALS;
    logic [2:0] next_transmit_phase;

    logic [5:0] pixel_counter = 6'd0;
    logic [8:0] transmit_counter = 9'd0;

    logic transmit_pixel_done;
    logic idle_done;

    
    assign transmit_pixel_done = (transmit_counter == TRANSMIT_CYCLES - 1);
    assign idle_done = start_displaying; // stop idling when frame requested
    assign done_displaying = finished_displaying;

    // set states from combinational logic each cycle
    always_ff @(negedge clk) begin
        state <= next_state;
        transmit_phase <= next_transmit_phase;
    end

    // signal for a cycle that the controller is finished displaying a frame
    always_ff @(posedge clk) begin
        if((state == TRANSMIT_FRAME) && (next_state == IDLE)) begin
            finished_displaying <= 1'b1;
        end
        else begin
            finished_displaying <= 1'b0;
        end
    end

    // set state transitions for idle vs. transmitting
    always_comb begin
        next_state = 1'bx;
        unique case (state)
            TRANSMIT_FRAME: // become idle when all pixels finish transmitting
                if ((pixel_counter == 6'd63) && (transmit_pixel_done))
                    next_state = IDLE;
                else
                    next_state = TRANSMIT_FRAME;
            IDLE: // start transmitting
                if (idle_done)
                    next_state = TRANSMIT_FRAME;
                else
                    next_state = IDLE;
        endcase
    end

    // set state transitions for while transmitting
    always_comb begin
        next_transmit_phase = READ_CH_VALS;
        if (state == TRANSMIT_FRAME) begin
            case (transmit_phase)
                READ_CH_VALS: // delay a clock cycle so memory output can update to the next pixel value
                    next_transmit_phase = LOAD_SREG;
                LOAD_SREG: // on this clock cycle the next pixel value is loaded onto the shift register
                    next_transmit_phase = TRANSMIT_PIXEL;
                TRANSMIT_PIXEL: // wait for pixel to be transmitted, then go to next pixel at the end
                    next_transmit_phase = transmit_pixel_done ? READ_CH_VALS : TRANSMIT_PIXEL;
            endcase
        end
    end

    // increment pixel index to the next pixel each time a pixel has been transmitted
    always_ff @(negedge clk) begin
        if ((state == TRANSMIT_FRAME) && transmit_pixel_done) begin
            pixel_counter <= pixel_counter + 1;
        end
    end


    // count how many cycles pixels have been transmitting for 
    always_ff @(negedge clk) begin
        if (transmit_phase == TRANSMIT_PIXEL) begin
            transmit_counter <= transmit_counter + 1;
        end
        else begin
            transmit_counter <= 9'd0;
        end
    end
    
    assign pixel = pixel_counter;

    assign load_sreg = (transmit_phase == LOAD_SREG);
    assign transmit_pixel = (transmit_phase == TRANSMIT_PIXEL);

    assign ready_to_display = (state==IDLE);

endmodule
