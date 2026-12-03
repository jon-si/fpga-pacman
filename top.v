`timescale 1ns / 1ps

module top(
    input clk,
    input rst,
    
    // Pmod JYSTK
    input jstk_miso,
    output jstk_mosi,
    output jstk_sck,
    output jstk_cs,
    
    // VGA display
    output [3:0] vgaRed,    // control red pixels
    output [3:0] vgaBlue,   // control blue pixels
    output [3:0] vgaGreen,  // control green pixels
    output Hsync,           // horizontal sync
    output Vsync            // vertical sync
    );
    // instantiation
    // clock
    wire clk_25M;
    wire clk_move;
    wire sample_en;
    wire rst_d;
    
    // Joystick data
    wire [9:0] joy_x;
    wire [9:0] joy_y;
    
    wire [3:0] joy_dir;
    
    // Joystick
    reg [3:0] joy_dir_meta;
    reg [3:0] joy_dir_sync;
    
    wire joystick_sample;
    
    // game
    wire [4:0] pac_x, pac_y;
    wire [4:0] ghostTL_x, ghostTL_y, ghostTR_x, ghostTR_y;
    wire [4:0] ghostBL_x, ghostBL_y, ghostBR_x, ghostBR_y;
    wire [1:0] lives;
    wire [1:0] game_state;
    wire [1:0] end_state;
    wire [3:0] buf_dir;
    
    // VGA
    wire [9:0] pixel_x, pixel_y;
    wire video_on;
    
    // pellet
    wire [4:0] map_x, map_y;
    wire inside_map;
    assign inside_map =
        (pixel_x >= 124 && pixel_x < 516) &&
        (pixel_y >= 23 && pixel_y < 457);
    
    assign map_x = inside_map ? (pixel_x - 124) / 14 : 0;
    assign map_y = inside_map ? (pixel_y - 23) / 14 : 0;
    wire has_pellet, all_eaten;
    
    
    // modules
    clk_divider(
        .clk(clk),
        .clk_25M(clk_25M),
        .clk_move(clk_move),
        .sample_en(sample_en)
    );
    
    debouncer deb_rst(.clk(clk), .sample_en(sample_en), .signal_in(rst), .signal_out(rst_d));
        
    always @(posedge clk_25M) begin
    
        if (rst_d) begin
            joy_dir_meta <= 4'b0000;
            joy_dir_sync <= 4'b0000;
        end
    
        else begin
            joy_dir_meta <= joy_dir;
            joy_dir_sync <= joy_dir_meta;
        end
    
    end
    
    assign buf_dir = joy_dir_sync;
    joystick_spi joystick_interface (
        .clk(clk), .rst(rst_d),    
        .miso(jstk_miso), .mosi(jstk_mosi),
        .sck(jstk_sck), .cs(jstk_cs),    
        .joy_x(joy_x), .joy_y(joy_y),
    
        .sample_valid(joystick_sample)
    );
    joystick_decoder joystick_direction (
        .clk(clk), .rst(rst_d),    
        .sample_valid(joystick_sample),    
        .joy_x(joy_x), .joy_y(joy_y),    
        .joy_dir(joy_dir)
    );
    
    // VGA sync (640 x 480) 
    vga_sync (
        .clk(clk_25M),
        .h_sync(Hsync), .v_sync(Vsync),
        .video_on(video_on),
        .pixel_x(pixel_x), .pixel_y(pixel_y)
    );
    
    // game
    game_top(
        .clk(clk_25M),
        .clk_move(clk_move),
        .rst(rst_d),
        .buf_dir(buf_dir),
        .all_eaten(all_eaten),
    
        .pac_x(pac_x), .pac_y(pac_y),
        .ghostTL_x(ghostTL_x), .ghostTL_y(ghostTL_y),
        .ghostTR_x(ghostTR_x), .ghostTR_y(ghostTR_y),
        .ghostBL_x(ghostBL_x), .ghostBL_y(ghostBL_y),
        .ghostBR_x(ghostBR_x), .ghostBR_y(ghostBR_y),
        .lives(lives),
        .game_state(game_state),
        .end_state(end_state)
    );
    
    // Pellet map
    pellet (
        .clk(clk_25M),
        .rst(rst_d),
        .x(map_x),.y(map_y),
        .is_player((map_x == pac_x) && (map_y == pac_y)),
        .has_pellet(has_pellet),
        .all_eaten(all_eaten)
    );
    
    // Pixel renderer
    game_render (
        .clk(clk_25M),
        .rst(rst_d),
        .pixel_x(pixel_x), .pixel_y(pixel_y),
        .pac_x (pac_x), .pac_y (pac_y),
        .ghostTL_x(ghostTL_x), .ghostTL_y(ghostTL_y),
        .ghostTR_x(ghostTR_x), .ghostTR_y(ghostTR_y),
        .ghostBL_x(ghostBL_x), .ghostBL_y(ghostBL_y),
        .ghostBR_x(ghostBR_x), .ghostBR_y(ghostBR_y),
        .lives(lives),
        .has_pellet(has_pellet),
        .end_state(end_state),
        // ghosts
        .video_on (video_on),
        .vga_r (vgaRed), .vga_b (vgaBlue), .vga_g (vgaGreen)
    );

endmodule
