module matrix_mac_2x2(
    input  logic        clk,
    input  logic        rst,
    input  logic        enable,
    input  logic        clear_acc,
    input  logic        mode,
    input  logic [7:0]  a00, a01, a10, a11,
    input  logic [7:0]  b00, b01, b10, b11,
    output logic [15:0] c00, c01, c10, c11,
    output logic        valid
);

// Pipeline valid signal - tracks when each stage has REAL data
logic stage1_valid, stage2_valid, stage3_valid;

// ===== Stage 1: Multiplications =====
logic [15:0] mult_a00b00, mult_a00b01;
logic [15:0] mult_a01b10, mult_a01b11;
logic [15:0] mult_a10b00, mult_a10b01;
logic [15:0] mult_a11b10, mult_a11b11;
logic        stage1_mode;  // Carry mode through pipeline

always_ff @(posedge clk) begin
    if (rst) begin
        mult_a00b00 <= 16'b0; mult_a00b01 <= 16'b0;
        mult_a01b10 <= 16'b0; mult_a01b11 <= 16'b0;
        mult_a10b00 <= 16'b0; mult_a10b01 <= 16'b0;
        mult_a11b10 <= 16'b0; mult_a11b11 <= 16'b0;
        stage1_valid <= 1'b0;
        stage1_mode <= 1'b0;
    end else begin
        if (enable) begin
            mult_a00b00 <= a00 * b00;
            mult_a00b01 <= a00 * b01;
            mult_a01b10 <= a01 * b10;
            mult_a01b11 <= a01 * b11;
            mult_a10b00 <= a10 * b00;
            mult_a10b01 <= a10 * b01;
            mult_a11b10 <= a11 * b10;
            mult_a11b11 <= a11 * b11;
            stage1_mode <= mode;
        end
        stage1_valid <= enable;  // Solo v�lido cuando enable est� activo
    end
end

// ===== Stage 2: Additions =====
logic [15:0] prod_c00, prod_c01, prod_c10, prod_c11;
logic        stage2_mode;

always_ff @(posedge clk) begin
    if (rst) begin
        prod_c00 <= 16'b0; prod_c01 <= 16'b0;
        prod_c10 <= 16'b0; prod_c11 <= 16'b0;
        stage2_valid <= 1'b0;
        stage2_mode <= 1'b0;
    end else begin
        if (stage1_valid) begin
            prod_c00 <= mult_a00b00 + mult_a01b10;
            prod_c01 <= mult_a00b01 + mult_a01b11;
            prod_c10 <= mult_a10b00 + mult_a11b10;
            prod_c11 <= mult_a10b01 + mult_a11b11;
            stage2_mode <= stage1_mode;
        end
        stage2_valid <= stage1_valid;
    end
end

// ===== Stage 3: Accumulation =====
logic [15:0] acc_c00, acc_c01, acc_c10, acc_c11;

always_ff @(posedge clk) begin
    if (rst || clear_acc) begin
        acc_c00 <= 16'b0; acc_c01 <= 16'b0;
        acc_c10 <= 16'b0; acc_c11 <= 16'b0;
        stage3_valid <= 1'b0;
    end else if (stage2_valid) begin  // Solo acumula cuando hay datos NUEVOS
        if (stage2_mode == 1'b0) begin  // MAC
            acc_c00 <= acc_c00 + prod_c00;
            acc_c01 <= acc_c01 + prod_c01;
            acc_c10 <= acc_c10 + prod_c10;
            acc_c11 <= acc_c11 + prod_c11;
        end else begin  // MUL only
            acc_c00 <= prod_c00;
            acc_c01 <= prod_c01;
            acc_c10 <= prod_c10;
            acc_c11 <= prod_c11;
        end
        stage3_valid <= 1'b1;
    end
end

assign c00 = acc_c00;
assign c01 = acc_c01;
assign c10 = acc_c10;
assign c11 = acc_c11;
assign valid = stage3_valid;

endmodule