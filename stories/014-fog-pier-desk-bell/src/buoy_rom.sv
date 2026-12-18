module buoy_rom (
    input  wire [2:0]  addr,
    output reg  [63:0] name,       // up to 8 chars, ASCII, little-endian
    output reg [127:0] flash_word  // up to 16 marks, ASCII ('.' = dot, '-' = dash, '_' = gap), little-endian
);
    // Format:
    // name       : left-justified, padded with 0. E.g. "FOGPIER" = {"R","E","I","P","G","O","F", 0}
    // flash_word : sequence of '.' (dot), '-' (dash), '_' (gap), left-justified, padded with 0

    always @* begin
        case (addr)
            3'd0: begin
                name       = {"R","E","I","P","G","O","F",8'd0}; // "FOGPIER"
                flash_word = {"-",".",".","_","-","_",".",".", 8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}; // -.._-. .. (invented)
            end
            3'd1: begin
                name       = {"R","E","N","A","L","P","S",8'd0}; // "SPLANNER"
                flash_word = {".",".",".","_","-","-",".","_",".",8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}; // ..._--._. (invented)
            end
            3'd2: begin
                name       = {"L","A","T","I","B","A","R",8'd0}; // "RABITAL"
                flash_word = {".","-",".","_","-",".",".","_",8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}; // .-._-.. (invented)
            end
            3'd3: begin
                name       = {"D","O","L","P","H","O","G",8'd0}; // "GOHPOLD"
                flash_word = {"-","-",".","_","-","_","-",".",8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}; // --._-.-. (invented)
            end
            3'd4: begin
                name       = {"E","M","U","B","E","C","A",8'd0}; // "ACUBEME"
                flash_word = {".",".","-",".","_","-",".",".",8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}; // ..-._-.. (invented)
            end
            3'd5: begin
                name       = {"N","O","T","S","E","R","P",8'd0}; // "PRESOTN"
                flash_word = {"-",".",".",".","_","-",".","-",8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0,8'd0}; // -..._-.-- (invented)
            end
            default: begin
                name       = 64'd0;
                flash_word = 128'd0;
            end
        endcase
    end

endmodule
