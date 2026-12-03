`timescale 1ns / 1ps

module game_render(
    input clk, rst,
    input [9:0] pixel_x,
    input [9:0] pixel_y,
    input [4:0] pac_x,
    input [4:0] pac_y,
    input wire [4:0] ghostTL_x, ghostTL_y, ghostTR_x, ghostTR_y,
    input wire [4:0] ghostBL_x, ghostBL_y, ghostBR_x, ghostBR_y,
    input wire [1:0] lives, 
    input wire has_pellet,
    input wire [1:0] end_state,
    input video_on,    
    output reg [3:0] vga_r,
    output reg [3:0] vga_g,
    output reg [3:0] vga_b
    );
    localparam PENDING = 0, WIN = 1, LOSE = 2; 
    
    wire is_wall;
    wire inside_map;
    
    wire [4:0] map_x, map_y;    
    wire [3:0] tile_pixel_x, tile_pixel_y;
    
    assign inside_map =
        (pixel_x >= 124 && pixel_x < 516) &&
        (pixel_y >= 23 && pixel_y < 457);
    
    assign map_x = (pixel_x - 124) / 14;
    assign map_y = (pixel_y - 23) / 14;    
    assign tile_pixel_x = (pixel_x - 124) % 14;
    assign tile_pixel_y = (pixel_y - 23) % 14;
    
    // 3x3 pellet centered inside tile
    wire pellet_pixel = 
        (tile_pixel_x >= 5 && tile_pixel_x <= 7) &&
        (tile_pixel_y >= 5 && tile_pixel_y <= 7);
    // 2-pixel wall border
    wire wall_pixel =
        (tile_pixel_x < 2) || (tile_pixel_x >= 12) ||
        (tile_pixel_y < 2) || (tile_pixel_y >= 12);
    
    // 10x10 sprite area inside tile
    wire sprite_pixel =
        (tile_pixel_x >= 2 && tile_pixel_x <= 11) &&
        (tile_pixel_y >= 2 && tile_pixel_y <= 11);
    
    wire start;
    // Check whether current tile contains Pac-Man
    wire is_pacman = (map_x == pac_x) && (map_y == pac_y);
    wire pacman_pixel;
    
    // Draw a 10x10 Pac-Man sprite
    assign pacman_pixel =
        (tile_pixel_x >= 2 && tile_pixel_x <= 11) &&
        (tile_pixel_y >= 2 && tile_pixel_y <= 11);
        
    // Ghosts
    wire ghostTL_pixel = (map_x == ghostTL_x) && (map_y == ghostTL_y) && sprite_pixel;
    wire ghostTR_pixel = (map_x == ghostTR_x) && (map_y == ghostTR_y) && sprite_pixel;
    wire ghostBL_pixel = (map_x == ghostBL_x) && (map_y == ghostBL_y) && sprite_pixel;
    wire ghostBR_pixel = (map_x == ghostBR_x) && (map_y == ghostBR_y) && sprite_pixel;
        
        
    // lives: three 12x12 blocks in the top margin
    wire life_pixel =
        (pixel_y >= 5 && pixel_y < 17) &&
        ( (pixel_x >= 124 && pixel_x < 136 && lives >= 1) ||
          (pixel_x >= 142 && pixel_x < 154 && lives >= 2) ||
          (pixel_x >= 160 && pixel_x < 172 && lives >= 3) );
    
    map(
        .x(map_x),
        .y(map_y),
        .is_wall(is_wall)
    );
    
    always @(*) begin
        if (!video_on) begin
            vga_r = 4'h0; vga_g = 4'h0; vga_b = 4'h0; // black (blank)   
        end else if (life_pixel) begin
            vga_r = 4'hC; vga_g = 4'h8; vga_b = 4'h0; // dark amber life block)     
        end else if (!inside_map) begin
            vga_r = 4'hF; vga_g = 4'hF; vga_b = 4'hF; // white (blank)
        end else if (is_pacman && pacman_pixel) begin
            vga_r = 4'hF; vga_g = 4'hF; vga_b = 4'h0; // yellow (pacman)
        end else if (ghostTL_pixel) begin 
            vga_r = 4'hF; vga_g = 4'h0; vga_b = 4'h0; // red (Blinky)
        end else if (ghostTR_pixel) begin
            vga_r = 4'hF; vga_g = 4'h5; vga_b = 4'hA; // pink (Pinky)
        end else if (ghostBL_pixel) begin
            vga_r = 4'h0; vga_g = 4'hF; vga_b = 4'hF; // cyan (Inky)
        end else if (ghostBR_pixel) begin
            vga_r = 4'hF; vga_g = 4'h8; vga_b = 4'h0; // orange (Clyde)
        end else if (is_wall && wall_pixel) begin
            case (end_state) // wall color
                WIN:     begin vga_r = 4'h3; vga_g = 4'hF; vga_b = 4'h1; end // green
                LOSE:    begin vga_r = 4'hF; vga_g = 4'h0; vga_b = 4'h4; end // red
                default: begin vga_r = 4'h0; vga_g = 4'h0; vga_b = 4'h8; end // blue
            endcase
        end else if (has_pellet && pellet_pixel) begin
            vga_r = 4'hF; vga_g = 4'hF; vga_b = 4'h5; // yellow (pellet)
        end else begin
            vga_r = 4'h0; vga_g = 4'h0; vga_b = 4'h0; // black (background)
        end   
    end
endmodule
