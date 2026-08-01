module FILO (
    input [7:0] in,
    input wr_en, rd_en, clk, rst,
    output full, empty,
    output reg [7:0] out,
    output reg [4:0] count
);

    // 16 entries of 8-bit wide memory
    reg [7:0] mem [15:0];

    // Status flags: full when 16 elements stored, empty when 0 elements stored
    assign full  = (count == 5'd16);
    assign empty = (count == 5'd0);

    always @(posedge clk) begin
        if (rst) begin
            out   <= 8'd0;
            count <= 5'd0;
        end else begin
            case ({rd_en & !empty, wr_en & !full})
                // PUSH ONLY (Write element to current count position, increment count)
                2'b01: begin
                    mem[count] <= in;
                    count      <= count + 1'b1;
                end

                // POP ONLY (Read element from top of stack (count-1), decrement count)
                2'b10: begin
                    out   <= mem[count - 1'b1];
                    count <= count - 1'b1;
                end

                // SIMULTANEOUS PUSH & POP (Replace top element with new data, out gets current top element)
                2'b11: begin
                    out                <= mem[count - 1'b1];
                    mem[count - 1'b1] <= in;
                    // count remains unchanged
                end

                // NO-OP or invalid operations (e.g. read when empty / write when full)
                default: begin
                    // Maintain current state
                end
            endcase
        end
    end

endmodule