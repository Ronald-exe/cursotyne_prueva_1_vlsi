`timescale 1ns/1ps

module matrix_mac_2x2_tb;
    reg        clk, rst, enable, clear_acc, mode;
    reg [7:0]  a00, a01, a10, a11;
    reg [7:0]  b00, b01, b10, b11;
    wire [15:0] c00, c01, c10, c11;
    wire        valid;
    
    matrix_mac_2x2 dut (.*);
    
    initial clk = 0;
    always #5 clk = ~clk;
    
    initial begin
        $dumpfile("matrix_mac.vcd");
        $dumpvars(0, matrix_mac_2x2_tb);
        
        // Reset
        rst = 1; enable = 0; mode = 0; clear_acc = 0;
        a00=0; a01=0; a10=0; a11=0;
        b00=0; b01=0; b10=0; b11=0;
        #20 rst = 0;
        
        // ============ Test 1: Basic matrix multiply ============
        $display("\n=== Test 1: Basic matrix multiply ===");
        
        @(posedge clk);
        // Setup inputs
        mode = 1;  // MUL only
        a00 = 2; a01 = 1;
        a10 = 0; a11 = 3;
        b00 = 3; b01 = 0;
        b10 = 1; b11 = 2;
        enable = 1;  // ? PULSO de UN ciclo
        
        @(posedge clk);
        enable = 0;  // ? Apaga inmediatamente
        
        // Espera que el pipeline complete (3 ciclos)
        repeat(3) @(posedge clk);
        
        #5;
        $display("Result matrix:");
        $display("[%2d %2d]  (expected: [7 2])", c00, c01);
        $display("[%2d %2d]  (expected: [3 6])", c10, c11);
        
        if (c00 == 7 && c01 == 2 && c10 == 3 && c11 == 6)
            $display("? Test 1 PASSED");
        else
            $display("? Test 1 FAILED");
        
        // ============ Test 2: Accumulate ============
        $display("\n=== Test 2: MAC mode - accumulate ===");
        
        @(posedge clk);
        mode = 0;  // MAC mode
        a00 = 1; a01 = 0;
        a10 = 0; a11 = 1;
        b00 = 2; b01 = 0;
        b10 = 0; b11 = 2;
        enable = 1;  // ? PULSO
        
        @(posedge clk);
        enable = 0;  // ? Apaga
        
        repeat(3) @(posedge clk);
        
        #5;
        $display("Accumulated result:");
        $display("[%2d %2d]  (expected: [9 2])", c00, c01);
        $display("[%2d %2d]  (expected: [3 8])", c10, c11);
        
        if (c00 == 9 && c01 == 2 && c10 == 3 && c11 == 8)
            $display("? Test 2 PASSED");
        else
            $display("? Test 2 FAILED");
        
        // ============ Test 3: Clear ============
        $display("\n=== Test 3: Clear accumulator ===");
        
        @(posedge clk);
        clear_acc = 1;
        
        @(posedge clk);
        @(posedge clk);
        clear_acc = 0;
        
        repeat(3) @(posedge clk);
        
        #5;
        $display("After clear:");
        $display("[%2d %2d]  (expected: [0 0])", c00, c01);
        $display("[%2d %2d]  (expected: [0 0])", c10, c11);
        
        if (c00 == 0 && c01 == 0 && c10 == 0 && c11 == 0)
            $display("? Test 3 PASSED");
        else
            $display("? Test 3 FAILED");
        
        $display("\n=== All tests complete! ===");
        #100;
        $finish;
    end
endmodule