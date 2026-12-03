`timescale 1ns / 1ps

module game_top(
    input wire clk, clk_move, rst,
    input wire [3:0] buf_dir,
    input wire all_eaten, 

    output wire [4:0] pac_x, pac_y,
    output wire [4:0] ghostTL_x, ghostTL_y, ghostTR_x, ghostTR_y,
    output wire [4:0] ghostBL_x, ghostBL_y, ghostBR_x, ghostBR_y,
    
    output reg [1:0] lives,
    output reg [1:0] game_state,
    output reg [1:0] end_state
    );
    localparam RESET = 0, IDLE = 1, ACTIVE = 2, END = 3;
    localparam PENDING = 0, WIN = 1, LOSE = 2;
    
    // Game state
    always @(posedge clk) begin
        if (rst) begin
            game_state <= RESET;
        end else begin
            case (game_state)
                RESET: begin
                    game_state <= IDLE;
                    lives <= 2'd3;
                    end_state <= PENDING;
                end
                IDLE: begin
                    if (lives == 0) begin 
                        game_state <= END;
                        end_state <= LOSE;
                    end else if (buf_dir != 4'b0000) game_state <= ACTIVE;
                end
                ACTIVE: begin
                    // if collision, (pacx == ghostx pacy== ghosty, lives -1 , state = idle
                    if ((pac_x == ghostTL_x && pac_y == ghostTL_y)
                        || (pac_x == ghostTR_x && pac_y == ghostTR_y)
                        || (pac_x == ghostBL_x && pac_y == ghostBL_y)
                        || (pac_x == ghostBR_x && pac_y == ghostBR_y)) begin
                        lives <= lives - 1;
                        game_state <= IDLE;
                    end
                    if (all_eaten) begin
                        game_state <= END;
                        end_state <= WIN;
                    end
                end
                END: begin
                    if (rst) game_state <= RESET;
                end
                default: begin game_state <= RESET; end
            endcase
        end
    end

    // Pacman    
    pacman player(
        .clk(clk),
        .clk_move(clk_move),
        .buff_dir(buf_dir),
        .game_state(game_state),
        .pac_x(pac_x),
        .pac_y(pac_y)
    );
   
    ghost_top ghosts(
        .clk(clk),
        .clk_move(clk_move),
        .rst(rst),
        .game_state(game_state),
        .ghostTL_x(ghostTL_x), .ghostTL_y(ghostTL_y),
        .ghostTR_x(ghostTR_x), .ghostTR_y(ghostTR_y),
        .ghostBL_x(ghostBL_x), .ghostBL_y(ghostBL_y),
        .ghostBR_x(ghostBR_x), .ghostBR_y(ghostBR_y)
    );
endmodule
