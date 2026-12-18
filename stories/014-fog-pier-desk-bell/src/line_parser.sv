module line_parser(
    input  wire         clk,
    input  wire         rst_n,
    input  wire [255:0] line_buf,
    input  wire [5:0]   line_len,
    input  wire         line_ready,
    output reg  [31:0]  verb,
    output reg  [127:0] arg,
    output reg          out_valid
);
    integer i;
    reg [3:0] vi;
    reg [4:0] ai;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            verb     <= 32'd0;
            arg      <= 128'd0;
            out_valid<= 1'b0;
        end else begin
            out_valid <= 1'b0;
            if (line_ready) begin
                // Verb: first 4 chars (byte 0..3, little-endian in buffer)
                for (vi = 0; vi < 4; vi = vi + 1) begin
                    if (vi < line_len)
                        verb[vi*8 +: 8] <= line_buf[vi*8 +: 8];
                    else
                        verb[vi*8 +: 8] <= 8'd0;
                end
                // Arg: next 16 chars (byte 4..19)
                for (ai = 0; ai < 16; ai = ai + 1) begin
                    if ((ai+4) < line_len)
                        arg[ai*8 +: 8] <= line_buf[(ai+4)*8 +: 8];
                    else
                        arg[ai*8 +: 8] <= 8'd0;
                end
                out_valid <= 1'b1;
            end
        end
    end

endmodule
