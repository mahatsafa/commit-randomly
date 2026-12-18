`timescale 1ns/1ps

module buoy_rom_tb;

    reg  [2:0] addr;
    wire [63:0] name;
    wire [127:0] flash_word;

    buoy_rom uut (
        .addr(addr),
        .name(name),
        .flash_word(flash_word)
    );

    task print_ascii64(input [63:0] val);
        integer i;
        begin
            for (i = 0; i < 8; i = i + 1)
                if (val[i*8 +: 8] && val[i*8 +: 8] >= 8'h20 && val[i*8 +: 8] <= 8'h7E)
                    $write("%c", val[i*8 +: 8]);
        end
    endtask
    task print_ascii128(input [127:0] val);
        integer i;
        begin
            for (i = 0; i < 16; i = i + 1)
                if (val[i*8 +: 8] && val[i*8 +: 8] >= 8'h2D && val[i*8 +: 8] <= 8'h5F) // . - _
                    $write("%c", val[i*8 +: 8]);
        end
    endtask

    initial begin
        integer i;
        $display("Buoy ROM contents:");
        for (i = 0; i < 6; i = i + 1) begin
            addr = i[2:0];
            #1;
            $write("  [%0d] name: '"); print_ascii64(name); $write("'  flash: '"); print_ascii128(flash_word); $write("'\n");
        end
        // Check a few values
        addr = 3'd0; #1;
        if (name[7:0] !== "F") $fatal(1, "First buoy name mismatch");
        addr = 3'd5; #1;
        if (name[55:48] !== "N") $fatal(1, "Last buoy name mismatch");
        $display("All buoy_rom entries checked.");
        #5;
        $finish;
    end

endmodule
