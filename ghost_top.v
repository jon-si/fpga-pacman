`timescale 1ns / 1ps

module ghost_top(
    input wire clk, clk_move, rst,
    input wire [1:0] game_state,
    // all 4 positions -> plug in all 4 positions into ghost
    output wire [4:0] ghostTL_x, ghostTL_y,
    output wire [4:0] ghostTR_x, ghostTR_y,
    output wire [4:0] ghostBL_x, ghostBL_y,
    output wire [4:0] ghostBR_x, ghostBR_y
    );
    
    wire [4:0] projTL_x, projTL_y; reg [1:0] TL_state;
    wire [4:0] projTR_x, projTR_y; reg [1:0] TR_state;
    wire [4:0] projBL_x, projBL_y; reg [1:0] BL_state;
    wire [4:0] projBR_x, projBR_y; reg [1:0] BR_state;
    
    reg [7:0] counter;
    localparam RESET = 0, IDLE = 1, ACTIVE = 2, END = 3;
    
    always @(posedge clk) begin
        if (game_state == RESET || game_state == IDLE || game_state == END) begin
            TL_state <= RESET; TR_state <= RESET; BL_state <= RESET; BR_state <= RESET;
            counter <= 0;
        end else if (game_state == ACTIVE) begin
            if (clk_move && counter < 250) counter <= counter + 1;
            // 5 seconds
            if (counter == 59) TL_state <= IDLE;
            if (counter > 59) TL_state <= ACTIVE;
            // 10 seconds
            if (counter == 119) TR_state <= IDLE;
            if (counter > 119) TR_state <= ACTIVE;
            // 15 seconds
            if (counter == 179) BL_state <= IDLE;
            if (counter > 179) BL_state <= ACTIVE;
            // 20 seconds
            if (counter == 239) BR_state <= IDLE;
            if (counter > 239) BR_state <= ACTIVE;
        end        
    end
    
    ghost ghost_tl(
        .clk(clk), .clk_move(clk_move), .rst(rst),
        .corner(0), .ghost_state(TL_state),
        .ghost1_x(projTR_x), .ghost1_y(projTR_y),
        .ghost2_x(projBL_x), .ghost2_y(projBL_y),
        .ghost3_x(projBR_x), .ghost3_y(projBR_y),
        
        .ghost_x(ghostTL_x), .ghost_y(ghostTL_y),
        .proj_x(projTL_x), .proj_y(projTL_y)
    );
    ghost ghost_tr(
        .clk(clk), .clk_move(clk_move), .rst(rst),
        .corner(1), .ghost_state(TR_state),
        .ghost1_x(projTL_x), .ghost1_y(projTL_y),
        .ghost2_x(projBL_x), .ghost2_y(projBL_y),
        .ghost3_x(projBR_x), .ghost3_y(projBR_y),
        
        .ghost_x(ghostTR_x), .ghost_y(ghostTR_y),
        .proj_x(projTR_x), .proj_y(projTR_y)
    );
    ghost ghost_bl(
        .clk(clk), .clk_move(clk_move), .rst(rst),
        .corner(2), .ghost_state(BL_state),
        .ghost1_x(projTL_x), .ghost1_y(projTL_y),
        .ghost2_x(projTR_x), .ghost2_y(projTR_y),
        .ghost3_x(projBR_x), .ghost3_y(projBR_y),
        
        .ghost_x(ghostBL_x), .ghost_y(ghostBL_y),
        .proj_x(projBL_x), .proj_y(projBL_y)
    );
    ghost ghost_br(
        .clk(clk), .clk_move(clk_move), .rst(rst),
        .corner(3), .ghost_state(BR_state),
        .ghost1_x(projTL_x), .ghost1_y(projTL_y),
        .ghost2_x(projTR_x), .ghost2_y(projTR_y),
        .ghost3_x(projBL_x), .ghost3_y(projBL_y),
        
        .ghost_x(ghostBR_x), .ghost_y(ghostBR_y),
        .proj_x(projBR_x), .proj_y(projBR_y)
    ); 
endmodule
