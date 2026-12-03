
`timescale 1ns / 1ps

module joystick_spi (
    input wire clk,          // 100 MHz Basys 3 clock
    input wire rst,

    input wire miso,
    output reg  mosi,
    output reg  sck,
    output reg  cs,

    output reg [9:0] joy_x,
    output reg [9:0] joy_y,
    output reg sample_valid
);

    // clock
    localparam HALF_PERIOD = 50;
    localparam CS_DELAY  = 1500; // 15 us
    localparam BYTE_DELAY = 1000; // 10 us
    localparam NEXT_DELAY = 2500; // 25 us
    localparam RELEASE_DELAY = 2000; // 20 us

    // states
    localparam WAIT_NEXT = 3'd0;
    localparam CS_SETUP = 3'd1;
    localparam LOAD_BYTE = 3'd2;
    localparam SPI_LOW = 3'd3;
    localparam SPI_HIGH = 3'd4;
    localparam BYTE_GAP = 3'd5;
    localparam CS_RELEASE = 3'd6;

    reg [2:0] state;

    reg [15:0] delay_count;
    reg [7:0] half_count;

    reg [2:0] byte_index;
    reg [2:0] bit_index;

    reg [7:0] tx_shift;
    reg [7:0] rx_shift;

    reg [7:0] x_low;
    reg [7:0] y_low;

    always @(posedge clk) begin
        if (rst) begin
            state <= WAIT_NEXT;

            delay_count <= 0;
            half_count <= 0;

            byte_index <= 0;
            bit_index <= 0;

            tx_shift <= 0;
            rx_shift <= 0;

            x_low <= 0; y_low <= 0;

            joy_x <= 10'd512; joy_y <= 10'd512;

            mosi <= 0; sck <= 0; cs <= 1;

            sample_valid <= 0;
        end
        else begin
            sample_valid <= 0;
            case (state)
                WAIT_NEXT: begin
                    sck <= 0;
                    mosi <= 0;
                    if (delay_count >= NEXT_DELAY - 1) begin
                        delay_count <= 0;
                        cs <= 0;
                        state <= CS_SETUP;
                    end else begin delay_count <= delay_count + 1; end
                end
                CS_SETUP: begin
                    if (delay_count >= CS_DELAY - 1) begin
                        delay_count <= 0;
                        byte_index <= 0;
                        state <= LOAD_BYTE;
                    end else begin delay_count <= delay_count + 1; end
                end
                LOAD_BYTE: begin
                    tx_shift <= 8'h00;
                    rx_shift <= 0;

                    bit_index <= 3'd7;
                    half_count <= 0;

                    mosi <= 0; sck <= 0;

                    state <= SPI_LOW;
                end
                SPI_LOW: begin
                    if (half_count >= HALF_PERIOD - 1) begin
                        half_count <= 0;
                        sck <= 1;
                        rx_shift <= {rx_shift[6:0], miso};
                        
                        state <= SPI_HIGH;
                    end else begin half_count <= half_count + 1; end
                end
                SPI_HIGH: begin
                    if (half_count >= HALF_PERIOD - 1) begin
                        half_count <= 0;
                        sck <= 0;
                        if (bit_index == 0) begin
                            // Current received byte is complete
                            case (byte_index)
                                // X low byte
                                3'd0: begin x_low <= rx_shift; end
                                // X high byte
                                3'd1: begin joy_x <= {rx_shift[1:0], x_low}; end
                                // Y low byte
                                3'd2: begin y_low <= rx_shift; end
                                // Y high byte
                                3'd3: begin joy_y <= {rx_shift[1:0], y_low}; end
                                // Button status byte
                                3'd4: begin sample_valid <= 1; end
                            endcase
                            if (byte_index == 4) begin
                                // All five bytes received
                                // Keep CS low for release delay
                                byte_index <= 0;
                                delay_count <= 0;
                                state <= CS_RELEASE;
                            end
                            else begin
                                byte_index <= byte_index + 1;
                                delay_count <= 0;
                                state <= BYTE_GAP;
                            end
                        end
                        else begin
                            bit_index <= bit_index - 1;
                            // Shift next MOSI bit
                            tx_shift <= {tx_shift[6:0], 1'b0};
                            mosi <= tx_shift[6];
                            state <= SPI_LOW;
                        end
                    end
                    else begin half_count <= half_count + 1; end
                end
                BYTE_GAP: begin
                    if (delay_count >= BYTE_DELAY - 1) begin
                        delay_count <= 0;
                        state <= LOAD_BYTE;
                    end else begin delay_count <= delay_count + 1; end
                end
                CS_RELEASE: begin
                    if (delay_count >= RELEASE_DELAY - 1) begin
                        delay_count <= 0;
                        cs <= 1;
                        state <= WAIT_NEXT;
                    end else begin delay_count <= delay_count + 1; end
                end
                default: begin
                    state <= WAIT_NEXT;

                    cs <= 1; sck <= 0; mosi <= 0;
                    delay_count <= 0;
                end
            endcase
        end
    end
endmodule
