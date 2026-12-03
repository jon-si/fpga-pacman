`timescale 1ns / 1ps

module pacman(
    input wire clk, clk_move,
    input wire [3:0] buff_dir,
    input wire [1:0] game_state, // reset, idle, active, end 
    output reg [4:0] pac_x, pac_y
    );

    reg [4:0] new_x, new_y, buf_x, buf_y;
    localparam LEFT = 4'b1000, RIGHT = 4'b0100, UP = 4'b0010, DOWN = 4'b0001, STILL = 4'b0000;
    localparam RESET = 0, IDLE = 1, ACTIVE = 2, END = 3;
    reg [3:0] buf_dir, cur_dir;
    
    wire new_is_wall, buf_is_wall;
    map new_loc(
        .x(new_x), .y(new_y),
        .is_wall(new_is_wall)
    );
    map buf_loc(
        .x(buf_x), .y(buf_y),
        .is_wall(buf_is_wall)
    );
    
    always @(posedge clk) begin
        if (game_state == RESET || game_state == IDLE) begin
            cur_dir <= STILL; buf_dir <= STILL;
            pac_x <= 5'd13; pac_y <= 5'd23;
        end else if (game_state == ACTIVE) begin
            if (buff_dir != STILL)
                buf_dir <= buff_dir;
            
            if (clk_move) begin
                if (!buf_is_wall) begin
                    pac_x <= buf_x; pac_y <= buf_y;
                    cur_dir <= buf_dir;
                end else if (!new_is_wall) begin
                    pac_x <= new_x; pac_y <= new_y;
                end
            end
        end    
    end
    
    always @(*) begin
        case (cur_dir)
            LEFT:  begin new_x <= pac_x - 1; new_y <= pac_y; end
            RIGHT: begin new_x <= pac_x + 1; new_y <= pac_y; end
            DOWN:  begin new_x <= pac_x; new_y <= pac_y + 1; end
            UP:    begin new_x <= pac_x; new_y <= pac_y - 1; end
            default: begin new_x <= pac_x; new_y <= pac_y; end
        endcase
        case (buf_dir)
            LEFT:  begin buf_x <= pac_x - 1; buf_y <= pac_y; end
            RIGHT: begin buf_x <= pac_x + 1; buf_y <= pac_y; end
            DOWN:  begin buf_x <= pac_x; buf_y <= pac_y + 1; end
            UP:    begin buf_x <= pac_x; buf_y <= pac_y - 1; end
            default: begin buf_x <= pac_x; buf_y <= pac_y; end
        endcase
    end
endmodule