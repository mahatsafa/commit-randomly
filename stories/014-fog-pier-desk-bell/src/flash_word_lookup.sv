module flash_word_lookup(
    input  wire         clk,
    input  wire         rst_n,
    input  wire         start,         // pulse: begin lookup
    input  wire [63:0]  name_arg,      // up to 8 chars, little-endian, space/0 padded
    output reg          found,         // high for 1 cycle on match
    output reg          miss,          // high for 1 cycle on miss
    output reg  [2:0]   buoy_idx,      // index if found
    output reg [127:0]  flash_word     // flash sequence of found buoy
);
    // Instantiate ROM
    reg  [2:0] scan_idx;
    reg        scanning;
    reg        match;

    reg  [63:0] rom_name;
    reg [127:0] rom_flash_word;

    buoy_rom rom (
        .addr(scan_idx),
        .name(rom_name),
        .flash_word(rom_flash_word)
    );

    // Compare 8 bytes, treating trailing spaces or zeros in input as pad
    function automatic is_match(input [63:0] a, input [63:0] b);
        integer i;
        begin
            is_match = 1'b1;
            for (i = 0; i < 8; i = i + 1) begin
                if (b[i*8 +: 8] === 8'd0 || b[i*8 +: 8] === 8'h20) begin
                    // trailing pad OK
                    ;
                end else if (a[i*8 +: 8] !== b[i*8 +: 8]) begin
                    is_match = 1'b0;
                end
            end
        end
    endfunction

    // State machine: on start, search ROM for a match, pulse found/miss
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            found       <= 1'b0;
            miss        <= 1'b0;
            scan_idx    <= 3'd0;
            scanning    <= 1'b0;
            match       <= 1'b0;
            buoy_idx    <= 3'd0;
            flash_word  <= 128'd0;
        end else begin
            found  <= 1'b0;
            miss   <= 1'b0;

            if (start && !scanning) begin
                scan_idx <= 3'd0;
                scanning <= 1'b1;
                match    <= 1'b0;
            end else if (scanning) begin
                if (is_match(rom_name, name_arg)) begin
                    found      <= 1'b1;
                    buoy_idx   <= scan_idx;
                    flash_word <= rom_flash_word;
                    scanning   <= 1'b0;
                end else if (scan_idx == 3'd5) begin
                    // Not found after last entry
                    miss      <= 1'b1;
                    flash_word<= 128'd0;
                    scanning  <= 1'b0;
                end else begin
                    scan_idx <= scan_idx + 1'b1;
                end
            end
        end
    end

endmodule
