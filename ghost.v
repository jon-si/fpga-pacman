`timescale 1ns / 1ps

module ghost(
    input clk, clk_move, rst,
    input [1:0] corner, // 0-3: determines corner
    
    input [4:0] ghost1_x, ghost1_y,
    input [4:0] ghost2_x, ghost2_y,
    input [4:0] ghost3_x, ghost3_y,
    input [1:0] ghost_state,
    
    output reg [4:0] ghost_x, ghost_y,
    output [4:0] proj_x, proj_y   

    );
    
    localparam RESET = 0, IDLE = 1, ACTIVE = 2, END = 3;
    localparam SETMASK = 0, GEN = 1, GETDIR = 2, CHECK = 3, COMMIT = 4;
    localparam LEFT = 2'd3, RIGHT = 2'd2, UP = 2'd1, DOWN = 2'd0;
    localparam THRESH_X = 14, THRESH_Y = 16;
    reg [2:0] move_state;
    reg [9:0] projection;
    reg [3:0] dir_mask; // LRUD
    reg [1:0] buff; 
    wire [4:0] x_l, y_l, x_r, y_r, x_u, y_u, x_d, y_d;
    wire [3:0] wall_mask; // LRUD
    reg [15:0] lfsr;
    reg [4:0] vert, hor;
    reg [4:0] target_x, target_y;
    reg [2:0] left_w, right_w, up_w, down_w; // weights  
    
    reg [1:0] curr_dir;
    reg has_dir;   // false until first move
    reg no_rev;    // true = reverse is currently masked
    wire [3:0] rev_bit = has_dir ? (4'b0001 << (curr_dir ^ 2'd1)) : 4'b0000;
    wire [3:0] eff_mask = no_rev ? (dir_mask & ~rev_bit) : dir_mask;
    // ghost corner
    initial begin
        dir_mask = 4'b1111;
    end
    always @(*) begin
      case (corner)
            2'd0: begin target_x = 5'd1; target_y = 5'd1; end // top left
            2'd1: begin target_x = 5'd26; target_y = 5'd1; end // top right
            2'd2: begin target_x = 5'd1; target_y = 5'd29; end // bottom left
            2'd3: begin target_x = 5'd26; target_y = 5'd29; end // bottom right
        endcase
    end
    // random number generator
    always @(posedge clk) begin
        if (rst) lfsr <= 16'hACE1 ^ {corner, 14'h0}; // different randomizer seed
        else lfsr <= {lfsr[14:0], lfsr[15]^lfsr[13]^lfsr[12]^lfsr[10]}; 
    end
    
    // distance calculator
    always @(*) begin
        if (ghost_x >= target_x) hor = ghost_x - target_x;
        else hor = target_x - ghost_x;
        if (ghost_y >= target_y) vert = ghost_y - target_y;
        else vert = target_y - ghost_y;
    end
    
    always @(*) begin
        left_w=0; right_w=0; up_w=0; down_w=0;
        if (eff_mask[3]) begin // left
            if (corner[0] == 0) begin // corner on the left
                if (hor > THRESH_X) left_w = 6;
                else left_w = 3;
            end else begin
                if (hor > THRESH_X) left_w = 1;
                else left_w = 3;
            end
        end
        if (eff_mask[2]) begin // right
            if (corner[0] == 0) begin // corner on the left
                if (hor > THRESH_X) right_w = 1;
                else right_w = 3;
            end else begin
                if (hor > THRESH_X) right_w = 6;
                else right_w = 3;
            end
        end
        if (eff_mask[1]) begin // up
            if (corner[1] == 0) begin // corner on the top
                if (vert > THRESH_Y) up_w = 6;
                else up_w = 3;
            end else begin
                if (vert > THRESH_Y) up_w = 1;
                else up_w = 3;
            end
        end
        if (eff_mask[0]) begin // down
            if (corner[1] == 0) begin // corner on the top
                if (vert > THRESH_Y) down_w = 1;
                else down_w = 3;
            end else begin
                if (vert > THRESH_Y) down_w = 6;
                else down_w = 3;
            end
        end
    end
    
    assign proj_x = projection[9:5];
    assign proj_y = projection[4:0];
    assign x_l = ghost_x-1, y_l = ghost_y, x_r = ghost_x+1, y_r = ghost_y; 
    assign x_u = ghost_x, y_u = ghost_y-1, x_d = ghost_x, y_d = ghost_y+1;  
    
    always @(posedge clk) begin
        if (ghost_state == RESET) begin
            if(corner == 0) begin ghost_x <= 5'd13; ghost_y <= 5'd13; end
            else if (corner == 1) begin ghost_x <= 5'd14; ghost_y <= 5'd13; end
            else if (corner == 2) begin ghost_x <= 5'd13; ghost_y <= 5'd14; end
            else if (corner == 3) begin ghost_x <= 5'd14; ghost_y <= 5'd14; end
            projection <= 10'b01101_01101;
            dir_mask <= 4'b1111;
            has_dir <= 0;
            no_rev  <= 1;
            curr_dir <= 0;
            move_state <= SETMASK;
        end else if (ghost_state == IDLE) begin
            ghost_x <= 5'd13; ghost_y <= 5'd11;
        end else if (ghost_state == ACTIVE) begin
            if (move_state == SETMASK) begin
                dir_mask <= ~wall_mask;
                no_rev <= 1'b1;
                move_state <= GEN;
                // end: set direction mask with new position
            end else if (move_state == GEN) begin
                if (eff_mask == 4'b0000) begin
                    if (no_rev) no_rev <= 1'b0;   // nothing else works: allow reverse, retry
                    else begin                    // truly boxed in: stay put this tick
                        projection <= {ghost_x, ghost_y};
                        move_state <= COMMIT;     // skip GETDIR/CHECK
                    end
                end else begin
                    projection <= random_proj(ghost_x, ghost_y, lfsr, left_w, right_w, up_w, down_w);
                    move_state <= GETDIR;
                end
                // end: set proj x and proj y
            end else if (move_state == GETDIR) begin
                buff <= direction(ghost_x, ghost_y, proj_x, proj_y);
                move_state <= CHECK;
                // end: get projected direction
            end else if (move_state == CHECK) begin
                if ((proj_x == ghost1_x && proj_y == ghost1_y)
                    || (proj_x == ghost2_x && proj_y == ghost2_y)
                    || (proj_x == ghost3_x && proj_y == ghost3_y)) begin
                    dir_mask[buff] <= 1'b0;
                    move_state <= GEN;
                end else move_state <= COMMIT;
                // end: mask out projected direction if collision detected
            end else if (move_state == COMMIT) begin
                if (clk_move) begin
                    if (proj_x != ghost_x || proj_y != ghost_y) begin
                        curr_dir <= buff;
                        has_dir <= 1'b1;
                    end
                    ghost_x <= proj_x;
                    ghost_y <= proj_y;
                    move_state <= SETMASK;
                end
            end           
            

        end    
    end
    
    function [1:0] direction;
        input [4:0] x, y, p_x, p_y;
        begin
            if (x-1 == p_x && y == p_y) direction = 2'd3;
            else if (x+1 == p_x && y == p_y) direction = 2'd2;
            else if (x == p_x && y-1 == p_y) direction = 2'd1;
            else if (x == p_x && y+1 == p_y) direction = 2'd0;
        end
    endfunction
    
    
    function [9:0] random_proj;
        input [4:0] x, y;
        input [15:0] random_num;
        input [2:0] lw, rw, uw, dw;
        reg [4:0] newx, newy;
        reg [4:0] total_weight, random;
        begin
            total_weight = lw + rw + uw + dw;
            newx = x; newy = y;
            if (total_weight != 0) begin
                random = random_num % total_weight;
                if (random < lw) newx = x - 1;
                else if (random < lw + rw) newx = x + 1;
                else if (random < lw + rw + uw) newy = y - 1;
                else newy = y + 1;
            end
            random_proj = {newx, newy};
        end
    endfunction
        
    map map_L (.x(x_l), .y(y_l), .is_wall(wall_mask[3]));
    map map_R (.x(x_r), .y(y_r), .is_wall(wall_mask[2]));
    map map_U (.x(x_u), .y(y_u), .is_wall(wall_mask[1]));
    map map_D (.x(x_d), .y(y_d), .is_wall(wall_mask[0]));
endmodule