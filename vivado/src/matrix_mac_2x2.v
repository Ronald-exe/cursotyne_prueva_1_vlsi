module matrix_mac_2x2(
    // standar signals
    input logic          clk,
    input logic          rst,
    input logic          enable,
    input logic          clear_acc,
    input logic          mode,

    //Matrix A (2x2)
    input logic [7:0]    a00, a01,
    input logic [7:0]    a10, a11,

    //Matrix B (2x2)
    input logic [7:0]    b00, b01,
    input logic [7:0]    b10, b11,

    //result Matrix C (2x2)
    output logic [15:0] c00, c01,
    output logic [15:0] c10, c11,
    output logic        valid
);

// ----------------- stage 1: Matrix multiplication -----------------
logic [15:0] mult_a00b00, mult_a00b01;
logic [15:0] mult_a01b10, mult_a01b11;
logic [15:0] mult_a10b00, mult_a10b01;  
logic [15:0] mult_a11b10, mult_a11b11;

always_ff@(posedge clk) begin    // register intit
    if(rst) begin
        mult_a00b00 <= 16'b0;
        mult_a00b01 <= 16'b0;
        mult_a01b10 <= 16'b0;
        mult_a01b11 <= 16'b0;
        mult_a10b00 <= 16'b0;
        mult_a10b01 <= 16'b0;  
        mult_a11b10 <= 16'b0;
        mult_a11b11 <= 16'b0;
    end else if (enable) begin     // asigned value to register
        mult_a00b00 <= a00 * b00;  //Row 1
        mult_a00b01 <= a00 * b01;
        mult_a01b10 <= a01 * b10;
        mult_a01b11 <= a01 * b11;

        mult_a10b00 <= a10 * b00;  //Row 2
        mult_a10b01 <= a10 * b01;  
        mult_a11b10 <= a11 * b10;
        mult_a11b11 <= a11 * b11;
    end
end

// ----------------- stage 2: Sum products (4 additions) -----------------\
logic [15:0] prod_c00, prod_c01;
logic [15:0] prod_c10, prod_c11;

always_ff@(posedge clk) begin    //initialize register
    if(rst) begin 
        prod_c00 <= 16'b0;
        prod_c01 <= 16'b0;
        prod_c10 <= 16'b0;
        prod_c11 <= 16'b0;
    end else if (enable) begin   // asigned value to register
        prod_c00 <= mult_a00b00 + mult_a01b10; //C00
        prod_c01 <= mult_a00b01 + mult_a01b11; //C01
        prod_c10 <= mult_a10b00 + mult_a11b10; //C10
        prod_c11 <= mult_a10b01 + mult_a11b11; //C11
    end
end

//----------- stage 3: Accumulation and output -----------------
logic [15:0] acc_c00, acc_c01;
logic [15:0] acc_c10, acc_c11;
logic [1:0]  valid_pipe;

always_ff@(posedge clk) begin
    if(rst || clear_acc )begin
        acc_c00 <= 16'b0;
        acc_c01 <= 16'b0;
        acc_c10 <= 16'b0;
        acc_c11 <= 16'b0;
    end
    else if (enable) begin
        if (mode) begin  // Accumulate mode
            acc_c00 <= acc_c00 + prod_c00;
            acc_c01 <= acc_c01 + prod_c01;
            acc_c10 <= acc_c10 + prod_c10;
            acc_c11 <= acc_c11 + prod_c11;
        end else begin     // Non-accumulate mode
            acc_c00 <= prod_c00;
            acc_c01 <= prod_c01;
            acc_c10 <= prod_c10;
            acc_c11 <= prod_c11;
        end
        valid_pipe <= {valid_pipe[0], enable};
    end
end
    // Outputs
    assign c00 = acc_c00;
    assign c01 = acc_c01;
    assign c10 = acc_c10;
    assign c11 = acc_c11;
    assign valid = valid_pipe[1];
endmodule