`timescale 1ns / 1ps

module debouncer(
    input clk, sample_en, signal_in,
    output reg signal_out
    );
    
    reg sync_0, sync_1 = 0;
    
    reg [2:0] stable_count = 0;
    initial signal_out = 0;     

    always @(posedge clk) begin
        sync_0 <= signal_in;
        sync_1 <= sync_0;
    end
    
//    initial signal_out = 0;
    always @(posedge clk) begin
        if (sample_en) begin
            if (sync_1 == signal_out) begin
                stable_count <= 0;
            end
            else if (stable_count == 4) begin
                signal_out <= sync_1;
                stable_count <= 0;
            end
            else begin
                stable_count <= stable_count + 1;
            end
        end
    end
endmodule
