`timescale 1ns / 1ps

module vga_sync(
    input clk,
    output reg h_sync,
    output reg v_sync,
    output video_on,
    output [9:0] pixel_x,
    output [9:0] pixel_y
    );
    
    // display is 640 x 480
    localparam h_display = 640;
    localparam v_display = 480;
    
    // porch values determined by industry standard
    localparam h_front = 16;
    localparam h_pulse = 96;
    localparam h_back = 48;
    localparam h_total = 800;
    
    localparam v_front = 10;
    localparam v_pulse = 2;
    localparam v_back = 33;
    localparam v_total = 525;
    
    reg [9:0] h_cnt, v_cnt = 0;
    
    // move h_cnt and v_cnt according to clock
    // 800x525=420000 ==> ~60 refreshes per second
    always @(posedge clk) begin
        if (h_cnt == h_total - 1) begin
            h_cnt <= 0;
            if (v_cnt == v_total - 1)
                v_cnt <= 0;
            else
                v_cnt <= v_cnt + 1;
        end else
            h_cnt <= h_cnt + 1;
    end
    
    // h_sync and v_sync use active low
    // sync pulses tell vga to reset back to pixel 0,0
    always @(posedge clk) begin
        h_sync <= ~((h_cnt >= h_display + h_front) && h_cnt < (h_display + h_front + h_pulse));
        v_sync <= ~((v_cnt >= v_display + v_front) && v_cnt < (v_display + v_front + v_pulse));
    end
    
    // if count values are in display region, move pixel coords accordingly
    // else, pixels move back to 0,0 and video is off (don't change any pixel)
    assign pixel_x = (h_cnt < h_display) ? h_cnt : 10'd0;
    assign pixel_y = (v_cnt < v_display) ? v_cnt : 10'd0;
    assign video_on = (h_cnt < h_display) && (v_cnt < v_display);  
endmodule
