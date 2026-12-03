`timescale 1ns / 1ps

module pellet(
    input clk, rst,
    input [4:0] x, y,
    input is_player,
    
    output has_pellet,
    output all_eaten
    );
    
    function [27:0] init_row(input [4:0] y);
        case(y)
            5'd1:  init_row = 28'b0111111111111001111111111110;
            5'd2:  init_row = 28'b0100001000001001000001000010;
            5'd3:  init_row = 28'b0100001000001001000001000010;
            5'd4:  init_row = 28'b0100001000001001000001000010;
            5'd5:  init_row = 28'b0111111111111111111111111110;
            5'd6:  init_row = 28'b0100001001000000001001000010;
            5'd7:  init_row = 28'b0100001001000000001001000010;
            5'd8:  init_row = 28'b0111111001111001111001111110;
            5'd9:  init_row = 28'b0000001000001001000001000000;
            5'd10: init_row = 28'b0000001000001001000001000000;
            5'd11: init_row = 28'b0000001000000000000001000000;
            5'd12: init_row = 28'b0000001000000000000001000000;
            5'd13: init_row = 28'b0000001000000000000001000000;
            5'd14: init_row = 28'b1111111000000000000001111111;
            5'd15: init_row = 28'b0000001000000000000001000000;
            5'd16: init_row = 28'b0000001000000000000001000000;
            5'd17: init_row = 28'b0000001000000000000001000000;
            5'd18: init_row = 28'b0000001001000000001001000000;
            5'd19: init_row = 28'b0000001001000000001001000000;
            5'd20: init_row = 28'b0111111111111001111111111110;
            5'd21: init_row = 28'b0100001000001001000001000010;
            5'd22: init_row = 28'b0100001000001001000001000010;
            5'd23: init_row = 28'b0111001111111001111111001110;
            5'd24: init_row = 28'b0001001001000000001001001000;
            5'd25: init_row = 28'b0001001001000000001001001000;
            5'd26: init_row = 28'b0111111001111001111001111110;
            5'd27: init_row = 28'b0100000000001001000000000010;
            5'd28: init_row = 28'b0100000000001001000000000010;
            5'd29: init_row = 28'b0111111111111111111111111110;
            default: init_row = 28'd0;
        endcase
    endfunction
    
    reg [27:0] pellets [0:30];
    reg [8:0] remaining;
    assign has_pellet = pellets[y][x];
    assign all_eaten = (remaining == 8'd0);
    
    integer i;
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 31; i = i + 1)
                pellets[i] <= init_row(i);
            remaining <= 9'd264;
        end else if (has_pellet && is_player) begin
            pellets[y][x] <= 1'b0;
            remaining <= remaining - 8'd1;
        end    
    end
endmodule
