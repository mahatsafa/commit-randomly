`timescale 1ns / 1ps

module line_buffer_tb;

    reg         clk;
    reg         rst_n;
    reg  [7:0]  rx_byte;
    reg         rx_valid;
    wire [255:0] line_buf;
    wire [5:0]   line_len;
    wire        line_ready;

    line_buffer uut (
        .clk(clk),
        .rst_n(rst_n),
        .rx_byte(rx_byte),
        .rx_valid(rx_valid),
        .line_buf(line_buf),
        .line_len(line_len),
        .line_ready(line_ready)
    );

    always #5 clk = ~clk;

    task send_char(input [7:0] c);
        begin
            @(posedge clk);
            rx_byte  <= c;
            rx_valid <= 1'b1;
            @(posedge clk);
            rx_valid <= 1'b0;
        end
    endtask

    initial begin
        clk      = 1'b0;
        rst_n    = 1'b0;
        rx_byte  = 8'd0;
        rx_valid = 1'b0;

        #20 rst_n = 1'b1;
        #20;

        $display("Starting line_buffer test with 'HELP'...");

        send_char(8'h48); // 'H'
        send_char(8'h45); // 'E'
        send_char(8'h4C); // 'L'
        send_char(8'h50); // 'P'
        send_char(8'h0D); // CR

        if (line_ready && line_len === 6'd4 && line_buf[31:0] === 32'h504C4548) begin
            $display("PASS: Captured 'HELP' line_len=%0d ready=%b", line_len, line_ready);
        end else begin
            $display("FAIL: Expected HELP (len 4), got len=%0d ready=%b buf=0x%08X",
                     line_len, line_ready, line_buf[31:0]);
            $finish;
        end

        #20;
        $finish;
    end

endmodule
