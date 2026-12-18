`timescale 1ns/1ps

module flash_word_lookup_tb;

    reg         clk;
    reg         rst_n;
    reg         start;
    reg  [63:0] name_arg;
    wire        found;
    wire        miss;
    wire [2:0]  buoy_idx;
    wire [127:0] flash_word;

    flash_word_lookup uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .name_arg(name_arg),
        .found(found),
        .miss(miss),
        .buoy_idx(buoy_idx),
        .flash_word(flash_word)
    );

    always #3 clk = ~clk;

    task lookup(input [63:0] name, input expect_found, input [2:0] want_idx, input [127:0] want_flash, input [32*8-1:0] tag);
        begin
            start = 1'b1; name_arg = name;
            @(posedge clk); start = 1'b0;
            repeat (8) @(posedge clk); // enough time to search all
            if (expect_found) begin
                if (!found) begin
                    $display("FAIL[%0s]: not found", tag);
                    $finish;
                end
                if (buoy_idx !== want_idx) begin
                    $display("FAIL[%0s]: wrong idx %0d, expect %0d", tag, buoy_idx, want_idx);
                    $finish;
                end
                if (flash_word !== want_flash) begin
                    $display("FAIL[%0s]: wrong flash_word", tag);
                    $finish;
                end
                $display("PASS[%0s]: idx=%0d", tag, buoy_idx);
            end else begin
                if (!miss) begin
                    $display("FAIL[%0s]: miss not signaled", tag);
                    $finish;
                end
                $display("PASS[%0s]: miss", tag);
            end
        end
    endtask

    initial begin
        clk = 0; rst_n = 0; start = 0; name_arg = 0;
        #9 rst_n = 1;
        #7;

        // Test: exact match (use ROM's "FOGPIER")
        lookup({"R","E","I","P","G","O","F",8'd0}, 1, 3'd0, 
            {"-",".",".","_","-","_",".",".", 8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}, "FOGPIER");

        // Test: padded with spaces
        lookup({"R","E","I","P","G","O","F"," "}, 1, 3'd0, 
            {"-",".",".","_","-","_",".",".", 8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}, "FOGPIERsp");

        // Test: second entry ("SPLANNER")
        lookup({"R","E","N","A","L","P","S",8'd0}, 1, 3'd1,
            {".",".",".","_","-","-",".","_",".",8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}, "SPLANNER");

        // Test: no match
        lookup({"Q","U","X","X","X","X","X","X"}, 0, 3'd0, 128'd0, "NOPE");

        // Test: empty arg
        lookup(64'd0, 0, 3'd0, 128'd0, "EMPTY");

        $display("All flash_word_lookup tests passed.");
        #20;
        $finish;
    end

endmodule
