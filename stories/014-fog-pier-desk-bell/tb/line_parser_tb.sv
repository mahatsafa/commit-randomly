`timescale 1ns/1ps

module line_parser_tb;

    reg clk;
    reg rst_n;
    reg [255:0] line_buf;
    reg [5:0] line_len;
    reg line_ready;
    wire [31:0] verb;
    wire [127:0] arg;
    wire out_valid;

    line_parser uut (
        .clk(clk),
        .rst_n(rst_n),
        .line_buf(line_buf),
        .line_len(line_len),
        .line_ready(line_ready),
        .verb(verb),
        .arg(arg),
        .out_valid(out_valid)
    );

    always #5 clk = ~clk;

    task drive_line(input [255:0] buf, input [5:0] len, input [127:0] want_verb, input [127:0] want_arg, input [7:0] tag);
        begin
            @(posedge clk);
            line_buf   <= buf;
            line_len   <= len;
            line_ready <= 1'b1;
            @(posedge clk);
            line_ready <= 1'b0;
            // Wait for valid out
            repeat (2) @(posedge clk);
            if (out_valid !== 1'b1) begin
                $display("FAIL[%0s]: out_valid not asserted", tag);
                $finish;
            end
            if (verb !== want_verb[31:0]) begin
                $display("FAIL[%0s]: verb=0x%08X expect=0x%08X", tag, verb, want_verb[31:0]);
                $finish;
            end
            if (arg !== want_arg) begin
                $display("FAIL[%0s]: arg=0x%032X expect=0x%032X", tag, arg, want_arg);
                $finish;
            end
            $display("PASS[%0s]", tag);
        end
    endtask

    initial begin
        clk = 1'b0;
        rst_n = 1'b0;
        line_buf = 0;
        line_len = 0;
        line_ready = 1'b0;

        #18 rst_n = 1'b1;
        #11;

        // Test 1: "HELP"
        drive_line(32'h504C4548, 6'd4, 32'h504C4548, 128'd0, "HELP");

        // Test 2: "FLASH FOGPIER"
        drive_line({
            8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,
            8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,
            8'h00,8'h00,8'h00,8'h00, // pad
            "R","E","I","P","G","O","F"," ","H","S","A","L","F" // backwards
        }, 6'd12,
            {"H","S","A","L"},
            {"F"," ","G","O","F","P","I","E","R",8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}
        , "FLASH");

        // Test 3: "L TST" (should verb="L   ", arg="TST" + pad)
        drive_line({
            8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,
            8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,
            8'h00,   "T","S","T"," ","L" // backwards, len=5
        }, 6'd5,
            {"L"," ",8'd0,8'd0},
            {"T","S","T",8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}
        , "LONE");

        // Test 4: pad: verb/arg all 0 for len=0
        drive_line(256'd0, 6'd0, 32'd0, 128'd0, "EMPTY");

        $display("All parser tests passed.");
        #20;
        $finish;
    end

endmodule
