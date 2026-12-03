`timescale 1ns / 1ps

module clk_divider(
    input clk,
    output reg clk_25M,
    output reg clk_move,
    output reg sample_en
    );
    
    reg count_25M = 0;
    initial clk_25M = 0;
    
    // 100 MHz / (2*2) = 25 MHz clock
    always @(posedge clk) begin
        count_25M <= ~count_25M;
        if (count_25M == 1'd1) clk_25M <= ~clk_25M;
    end
    
    reg [25:0] move_counter;
    initial clk_25M = 0;
    
    // 12 Hz
    initial move_counter = 0;
    initial clk_move = 0;
   always @(posedge clk_25M) begin
        if (move_counter == 22'd2083332) begin
            move_counter <= 0;
            clk_move <= 1'b1;
        end else begin
            move_counter <= move_counter + 1'b1;
            clk_move <= 1'b0;
        end
    end
    
    reg [15:0] sample_counter = 0;
    
    always @(posedge clk_25M) begin
        if (sample_counter == 49999) begin
            sample_counter <= 0;
            sample_en <= 1;
        end else begin
            sample_counter <= sample_counter + 1;
            sample_en <= 0;
        end
    end
endmodule
