`timescale 1ns/1ps

module verb_decoder_tb;

    reg  [31:0] verb;
    wire [2:0]  opcode;
    wire        bad_verb;

    verb_decoder uut (
        .verb(verb),
        .opcode(opcode),
        .bad_verb(bad_verb)
    );

    task check(input [31:0] v, input [2:0] want_op, input want_bad, input [31:0] tag);
        begin
            verb = v;
            #1;
            if (opcode !== want_op || bad_verb !== want_bad) begin
                $display("FAIL[%0s]: verb=0x%08X opcode=%b bad_verb=%b (expect opcode=%b bad_verb=%b)",
                  tag, v, opcode, bad_verb, want_op, want_bad);
                $finish;
            end else
                $display("PASS[%0s]", tag);
        end
    endtask

    initial begin
        // "HELP" (little-endian)
        check({"P","L","E","H"}, 3'b100, 1'b0, "HELP");
        // "FLASH"
        check({"H","S","A","L"}, 3'b010, 1'b0, "FLASH");
        // "LIST"
        check({"T","S","I","L"}, 3'b001, 1'b0, "LIST");
        // lower-case (not valid)
        check({"p","l","e","h"}, 3'b000, 1'b1, "help");
        // all zero (blank input)
        check(32'd0, 3'b000, 1'b0, "zero");
        // random verb
        check({"F","O","O","X"}, 3'b000, 1'b1, "FOOX");
        // Single letter "L   "
        check({8'd0,8'd0,8'd0,"L"}, 3'b000, 1'b1, "L   ");
        $display("All verb_decoder tests passed.");
        #5;
        $finish;
    end

endmodule
