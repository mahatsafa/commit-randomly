module flash_word_engine #(
    parameter DOT_LEN  = 8'd5,   // ticks for a dot
    parameter DASH_LEN = 8'd15,  // ticks for a dash
    parameter GAP_LEN  = 8'd7    // ticks for a gap
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start,           // pulse: start a sequence
    input  wire  [2:0] buoy_idx,        // select buoy 0..5
    input  wire        tick,            // advance mark/gap by one tick
    output reg         busy,            // high while marking sequence
    output reg         flash_on,        // high when light is ON
    output reg         done,            // pulse: finished sequence
    // for test/demo:
    output reg  [3:0]  mark_idx,        // which mark (0..15)
    output reg  [7:0]  mark_chr         // current ASCII mark: '.', '-', '_', 0
);

    // . - _ pattern:
    // '.' = dot, '-' = dash, '_' = gap/off, 0 = end
    reg         latch;
    reg  [3:0]  idx;
    reg  [7:0]  curr_chr;
    reg  [7:0]  cnt;
    reg  [127:0] flash_word;
    reg  [63:0]  _name_unused;

    // ROM instance
    buoy_rom rom (
        .addr(buoy_idx),
        .name(_name_unused),
        .flash_word(flash_word)
    );

    localparam S_IDLE  = 2'd0,
               S_MARK  = 2'd1,
               S_GAP   = 2'd2,
               S_DONE  = 2'd3;

    reg [1:0] state;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= S_IDLE;
            busy      <= 1'b0;
            flash_on  <= 1'b0;
            done      <= 1'b0;
            idx       <= 4'd0;
            cnt       <= 8'd0;
            mark_chr  <= 8'd0;
            mark_idx  <= 4'd0;
            curr_chr  <= 8'd0;
        end else begin
            done <= 1'b0;
            case (state)
                S_IDLE: begin
                    busy     <= 1'b0;
                    flash_on <= 1'b0;
                    idx      <= 4'd0;
                    cnt      <= 8'd0;
                    mark_chr <= flash_word[7:0];
                    mark_idx <= 4'd0;
                    curr_chr <= flash_word[7:0];
                    if (start) begin
                        state    <= S_MARK;
                        busy     <= 1'b1;
                        mark_chr <= flash_word[7:0];
                        curr_chr <= flash_word[7:0];
                        idx      <= 4'd0;
                        cnt      <= 8'd0;
                    end
                end
                S_MARK: begin
                    curr_chr <= flash_word[idx*8 +: 8];
                    mark_chr <= flash_word[idx*8 +: 8];
                    mark_idx <= idx;
                    if (curr_chr == 8'd0) begin
                        state <= S_DONE;
                        flash_on <= 1'b0;
                    end else if (curr_chr == ".") begin
                        if (tick) begin
                            flash_on <= 1'b1;
                            if (cnt < DOT_LEN-1) begin
                                cnt <= cnt + 1;
                            end else begin
                                cnt <= 0;
                                state <= S_GAP;
                                flash_on <= 1'b0;
                            end
                        end
                    end else if (curr_chr == "-") begin
                        if (tick) begin
                            flash_on <= 1'b1;
                            if (cnt < DASH_LEN-1) begin
                                cnt <= cnt + 1;
                            end else begin
                                cnt <= 0;
                                state <= S_GAP;
                                flash_on <= 1'b0;
                            end
                        end
                    end else if (curr_chr == "_") begin
                        if (tick) begin
                            flash_on <= 1'b0;
                            if (cnt < GAP_LEN-1) begin
                                cnt <= cnt + 1;
                            end else begin
                                cnt <= 0;
                                idx <= idx + 1;
                                curr_chr <= flash_word[(idx+1)*8 +: 8];
                                state <= S_MARK;
                            end
                        end
                    end else begin
                        // treat unknown as end
                        state <= S_DONE;
                        flash_on <= 1'b0;
                    end
                end
                S_GAP: begin
                    if (tick) begin
                        flash_on <= 1'b0;
                        if (cnt < GAP_LEN-1) begin
                            cnt <= cnt + 1;
                        end else begin
                            cnt <= 0;
                            idx <= idx + 1;
                            curr_chr <= flash_word[(idx+1)*8 +: 8];
                            state <= S_MARK;
                        end
                    end
                end
                S_DONE: begin
                    busy    <= 1'b0;
                    flash_on<= 1'b0;
                    done    <= 1'b1;
                    state   <= S_IDLE;
                end
                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
