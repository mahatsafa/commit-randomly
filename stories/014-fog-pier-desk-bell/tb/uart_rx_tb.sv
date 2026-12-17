`timescale 1ns / 1ps

module uart_rx_tb;

    parameter CLKS_PER_BIT = 16;
    parameter BIT_PERIOD   = 10 * CLKS_PER_BIT;

    reg        clk;
    reg        rst_n;
    reg        rx;
    wire [7:0] rx_data;
    wire       rx_busy;
    wire       rx_done;
    wire       rx_err;

    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .rx(rx),
        .rx_data(rx_data),
        .rx_busy(rx_busy),
        .rx_done(rx_done),
        .rx_err(rx_err)
    );

    always #5 clk = ~clk;

    task send_byte(input [7:0] data);
        integer i;
        begin
            rx = 1'b0;
            #(BIT_PERIOD);
            for (i = 0; i < 8; i = i + 1) begin
                rx = data[i];
                #(BIT_PERIOD);
            end
            rx = 1'b1;
            #(BIT_PERIOD);
        end
    endtask

    initial begin
        clk   = 1'b0;
        rst_n = 1'b0;
        rx    = 1'b1;

        #20 rst_n = 1'b1;
        #20;

        $display("Starting UART RX smoke test...");
        send_byte(8'h46);

        @(posedge clk);
        while (!rx_done && !rx_err) @(posedge clk);

        if (rx_done && rx_data === 8'h46 && !rx_err) begin
            $display("PASS: Received byte 0x%02X ('%c')", rx_data, rx_data);
        end else begin
            $display("FAIL: Expected 0x46, got 0x%02X (err=%b done=%b)", rx_data, rx_err, rx_done);
            $finish;
        end

        #50;
        $finish;
    end

endmodule
