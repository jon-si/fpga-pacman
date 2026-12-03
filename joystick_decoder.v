
`timescale 1ns / 1ps

module joystick_decoder (
    input wire clk, rst,
    input wire sample_valid,
    input wire [9:0] joy_x, joy_y,

    output reg [3:0] joy_dir
);

    // Direction encoding (same as your Pac-Man module)
    localparam LEFT = 4'b1000, RIGHT = 4'b0100, UP = 4'b0010, DOWN = 4'b0001, STILL = 4'b0000;

    // Joystick center
    localparam CENTER = 10'd512;

    // Dead zone thresholds
    localparam LOW_THRESHOLD = 10'd350, HIGH_THRESHOLD = 10'd674;

    wire [9:0] dx, dy;

    // Distance from center
    assign dx = (joy_x >= CENTER) ? joy_x - CENTER : CENTER - joy_x;
    assign dy = (joy_y >= CENTER) ? joy_y - CENTER : CENTER - joy_y;

    reg [3:0] next_dir;

    // Determine joystick direction
    always @(*) begin
        next_dir = STILL;
        // Check whether either axis is outside dead zone
        if ((joy_x < LOW_THRESHOLD) || (joy_x > HIGH_THRESHOLD) ||
            (joy_y < LOW_THRESHOLD) || (joy_y > HIGH_THRESHOLD)) begin
            // Check if X is outside dead zone
            if ((joy_x < LOW_THRESHOLD) || (joy_x > HIGH_THRESHOLD)) begin
                // Check if Y is also outside dead zone
                if ((joy_y < LOW_THRESHOLD) || (joy_y > HIGH_THRESHOLD)) begin
                    // Both axes active: choose stronger axis
                    if (dx >= dy) begin
                        if (joy_x < LOW_THRESHOLD) next_dir = LEFT;
                        else next_dir = RIGHT;
                    end
                    else begin
                        if (joy_y < LOW_THRESHOLD) next_dir = DOWN;
                        else next_dir = UP;
                    end
                end
                else begin
                    if (joy_x < LOW_THRESHOLD) next_dir = LEFT;
                    else next_dir = RIGHT;
                end
            end
            else begin
                if (joy_y < LOW_THRESHOLD) next_dir = DOWN;
                else next_dir = UP;
            end
        end
    end

    // Update direction only when a new joystick sample arrives
    always @(posedge clk) begin
        if (rst) joy_dir <= STILL;
        else if (sample_valid) joy_dir <= next_dir;
    end
endmodule
