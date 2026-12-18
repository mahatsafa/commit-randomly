`timescale 1ns/1ps

module flash_word_engine_tb;

    reg        clk;
    reg        rst_n;
    reg        start;
    reg  [2:0] buoy_idx;
    wire       busy;
    wire       flash_on;
    wire       done;
    wire [3:0] mark_idx;
    wire [7:0] mark_chr;

    reg        tick;

    localparam DOT_LEN  = 3;
    localparam DASH_LEN = 7;
    localparam GAP_LEN  = 4;
    localparam TICK_PERIOD = 2;

    flash_word_engine #(
        .DOT_LEN(DOT_LEN),
        .DASH_LEN(DASH_LEN),
        .GAP_LEN(GAP_LEN)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .buoy_idx(buoy_idx),
        .tick(tick),
        .busy(busy),
        .flash_on(flash_on),
        .done(done),
        .mark_idx(mark_idx),
        .mark_chr(mark_chr)
    );

    always #1 clk = ~clk;

    // Generate a periodic tick
    reg [7:0] tick_div;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tick <= 0;
            tick_div <= 0;
        end else begin
            if (tick_div < TICK_PERIOD-1) begin
                tick_div <= tick_div + 1;
                tick <= 0;
            end else begin
                tick_div <= 0;
                tick <= 1;
            end
        end
    end

    // Print the marks as time diagrams
    task run_seq(input [2:0] idx, input [127:0] expect_str);
        integer i;
        integer step;
        reg [1023:0] diagram;
        begin
            $display("Testing flash sequence for buoy %0d...", idx);
            start    = 0;
            buoy_idx = idx;
            @(posedge clk);
            start = 1;
            @(posedge clk);
            start = 0;
            step = 0;
            diagram = "";
            while (!uut.busy) @(posedge clk);
            while (uut.busy) begin
                diagram = {diagram, (flash_on ? "^" : "_")};
                //@(posedge clk);
                step = step + 1;
                @(posedge clk);
            end
            $display("Flash pattern: %0s", diagram);
            if (!done) begin
                $display("FAIL: done not set after busy dropped");
                $finish;
            end
            @(posedge clk);
        end
    endtask

    initial begin
        clk     = 0;
        rst_n   = 0;
        start   = 0;
        buoy_idx= 0;

        #5 rst_n = 1;
        #5;

        run_seq(3'd0, "-.._-. ..");
        run_seq(3'd1, "..._--._.");
        run_seq(3'd5, "-..._-.--");
        $display("All flash_word_engine tests ran.");
        #20;
        $finish;
    end

endmodule
