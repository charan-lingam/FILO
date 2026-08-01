`timescale 1ns/1ps

module FILO_tb;

    reg [7:0] in;
    reg wr_en;
    reg rd_en;
    reg clk;
    reg rst;

    wire full;
    wire empty;
    wire [7:0] out;
    wire [4:0] count;

    integer errors = 0;
    integer i;

    // Instantiate FILO module
    FILO uut (
        .in(in),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .clk(clk),
        .rst(rst),
        .full(full),
        .empty(empty),
        .out(out),
        .count(count)
    );

    // Clock generation (10ns period -> 100MHz)
    always #5 clk = ~clk;

    initial begin
        // Setup waveform dumping
        $dumpfile("FILO_tb.vcd");
        $dumpvars(0, FILO_tb);

        // Initialize signals
        clk   = 0;
        rst   = 1;
        wr_en = 0;
        rd_en = 0;
        in    = 8'd0;

        #20;
        @(negedge clk);
        rst = 0;
        @(negedge clk);

        // Test 1: Check Reset State
        $display("--- Test 1: Initial Reset State ---");
        if (!empty || full || count != 5'd0) begin
            $display("[FAIL] Reset state invalid: empty=%b, full=%b, count=%d", empty, full, count);
            errors = errors + 1;
        end else begin
            $display("[PASS] Reset state valid: empty=%b, full=%b, count=%d", empty, full, count);
        end

        // Test 2: Push 5 values (0x10 to 0x14)
        $display("\n--- Test 2: Pushing 5 elements ---");
        for (i = 0; i < 5; i = i + 1) begin
            wr_en <= 1;
            rd_en <= 0;
            in    <= 8'h10 + i;
            @(negedge clk);
        end
        wr_en <= 0;
        @(negedge clk);

        if (count != 5'd5 || empty || full) begin
            $display("[FAIL] Push count mismatch: expected count=5, got count=%d", count);
            errors = errors + 1;
        end else begin
            $display("[PASS] 5 items pushed successfully, count=%d", count);
        end

        // Test 3: Pop 5 values and check LIFO order (0x14, 0x13, 0x12, 0x11, 0x10)
        $display("\n--- Test 3: Popping 5 elements (LIFO check) ---");
        for (i = 4; i >= 0; i = i - 1) begin
            rd_en <= 1;
            wr_en <= 0;
            @(negedge clk);
            if (out != (8'h10 + i)) begin
                $display("[FAIL] Pop value mismatch: expected 0x%02X, got 0x%02X", 8'h10 + i, out);
                errors = errors + 1;
            end else begin
                $display("[PASS] Pop correctly received: 0x%02X (count=%d)", out, count);
            end
        end
        rd_en <= 0;
        @(negedge clk);

        if (!empty || count != 5'd0) begin
            $display("[FAIL] Expected empty FILO after 5 pops, count=%d, empty=%b", count, empty);
            errors = errors + 1;
        end else begin
            $display("[PASS] FILO is empty after 5 pops, count=%d", count);
        end

        // Test 4: Fill FILO to capacity (16 items)
        $display("\n--- Test 4: Filling FILO to 16 elements (Full check) ---");
        for (i = 0; i < 16; i = i + 1) begin
            wr_en <= 1;
            rd_en <= 0;
            in    <= 8'hA0 + i;
            @(negedge clk);
        end
        wr_en <= 0;
        @(negedge clk);

        if (!full || count != 5'd16) begin
            $display("[FAIL] Expected full FILO: count=%d (expected 16), full=%b", count, full);
            errors = errors + 1;
        end else begin
            $display("[PASS] FILO successfully filled to capacity: count=%d, full=%b", count, full);
        end

        // Test 5: Overflow test (try pushing when full)
        $display("\n--- Test 5: Overflow Protection ---");
        wr_en <= 1;
        in    <= 8'hFF;
        @(negedge clk);
        wr_en <= 0;
        @(negedge clk);

        if (count != 5'd16 || !full) begin
            $display("[FAIL] Overflow check failed: count changed to %d", count);
            errors = errors + 1;
        end else begin
            $display("[PASS] Overflow prevented, count remains %d, full=%b", count, full);
        end

        // Test 6: Pop 1 element so count becomes 15
        $display("\n--- Test 6: Pop 1 element from full FILO ---");
        rd_en <= 1;
        wr_en <= 0;
        @(negedge clk);
        rd_en <= 0;
        if (out != 8'hAF) begin
            $display("[FAIL] Pop from full mismatch: expected 0xAF, got 0x%02X", out);
            errors = errors + 1;
        end else begin
            $display("[PASS] Pop from full succeeded: popped 0x%02X, count=%d", out, count);
        end
        @(negedge clk);

        // Test 7: Simultaneous Push & Pop
        // Current count = 15. Top element at index 14 is 8'hAE.
        // We do simultaneous read (pops 8'hAE) and write (stores 8'h77 into top). Count stays 15.
        $display("\n--- Test 7: Simultaneous Push & Pop ---");
        rd_en <= 1;
        wr_en <= 1;
        in    <= 8'h77;
        @(negedge clk);
        if (out != 8'hAE) begin
            $display("[FAIL] Simultaneous read output mismatch: expected 0xAE, got 0x%02X", out);
            errors = errors + 1;
        end else begin
            $display("[PASS] Simultaneous read returned expected top element: 0x%02X (count=%d)", out, count);
        end

        rd_en <= 0;
        wr_en <= 0;
        @(negedge clk);

        // Pop top element to verify replacement with 8'h77
        rd_en <= 1;
        @(negedge clk);
        if (out != 8'h77) begin
            $display("[FAIL] Replaced top element read mismatch: expected 0x77, got 0x%02X", out);
            errors = errors + 1;
        end else begin
            $display("[PASS] Replaced top element correctly read back: 0x%02X", out);
        end
        rd_en <= 0;
        @(negedge clk);

        // Summary
        $display("\n==========================================");
        if (errors == 0) begin
            $display("   ALL TESTBENCH TESTS PASSED SUCCESSFULLY!  ");
        end else begin
            $display("   TESTBENCH FAILED WITH %d ERROR(S).   ", errors);
        end
        $display("==========================================\n");

        $finish;
    end

endmodule
