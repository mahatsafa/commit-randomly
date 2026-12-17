module line_buffer #(
    parameter MAX_LEN = 32
)(
    input  wire         clk,
    input  wire         rst_n,
    input  wire [7:0]   rx_byte,
    input  wire         rx_valid,
    output reg  [255:0] line_buf,
    output reg  [5:0]   line_len,
    output reg          line_ready
);

    reg clear_pending;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            line_buf      <= 256'd0;
            line_len      <= 6'd0;
            line_ready    <= 1'b0;
            clear_pending <= 1'b0;
        end else begin
            line_ready <= 1'b0;

            if (rx_valid) begin
                if (rx_byte == 8'h0D) begin
                    line_ready    <= 1'b1;
                    clear_pending <= 1'b1;
                end else if (rx_byte == 8'h0A) begin
                    // Line feed diabaikan untuk mendukung urutan CRLF
                end else begin
                    if (clear_pending) begin
                        line_buf                      <= 256'd0;
                        line_buf[7:0]                 <= rx_byte;
                        line_len                      <= 6'd1;
                        clear_pending                 <= 1'b0;
                    end else if (line_len < MAX_LEN) begin
                        line_buf[(line_len * 8) +: 8] <= rx_byte;
                        line_len                      <= line_len + 6'd1;
                    end
                end
            end
        end
    end

endmodule
