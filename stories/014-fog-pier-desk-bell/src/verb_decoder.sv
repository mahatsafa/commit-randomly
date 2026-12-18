module verb_decoder(
    input  wire [31:0] verb,
    output reg  [2:0]  opcode,     // [2]=HELP, [1]=FLASH, [0]=LIST
    output reg         bad_verb
);
    // ASCII codes, little-endian ("HELP" = "H","E","L","P" = 8'h48,8'h45,8'h4C,8'h50)
    localparam [31:0] VERB_HELP  = {"P","L","E","H"};
    localparam [31:0] VERB_FLASH = {"H","S","A","L"};
    localparam [31:0] VERB_LIST  = {"T","S","I","L"};

    always @* begin
        opcode   = 3'b000;
        bad_verb = 1'b0;
        if (verb == VERB_HELP)
            opcode = 3'b100;
        else if (verb == VERB_FLASH)
            opcode = 3'b010;
        else if (verb == VERB_LIST)
            opcode = 3'b001;
        else if (verb == 32'd0)
            bad_verb = 1'b0; // treat all-zero as no command (not "bad")
        else
            bad_verb = 1'b1;
    end
endmodule
