module accelerator_core (
    input  logic         clk,
    input  logic         wb_rst_i,

    input  logic [31:0]  reg_a,       // cipher0 (v0_enc)
    input  logic [31:0]  reg_b,       // cipher1 (v1_enc)
    input  logic [31:0]  key0,
    input  logic [31:0]  key1,
    input  logic [31:0]  key2,
    input  logic [31:0]  key3,

    output logic         overflow,
    output logic [31:0]  reg_result,     // plaintext0 (v0)
    output logic [31:0]  reg_result1     // plaintext1 (v1)
);

    logic [31:0] v0, v1, sum;
    logic [31:0] i;

    parameter [31:0] DELTA = 32'h9E3779B9;
    logic [31:0] v0_dec, v1_dec;

    always_comb begin
        v0 = reg_a;
        v1 = reg_b;
        sum = DELTA * 32;

        for (i = 0; i < 32; i = i + 1) begin
            v1 = v1 - (((v0 << 4) + key2) ^ (v0 + sum) ^ ((v0 >> 5) + key3));
            v0 = v0 - (((v1 << 4) + key0) ^ (v1 + sum) ^ ((v1 >> 5) + key1));
            sum = sum - DELTA;
        end

        v0_dec = v0;
        v1_dec = v1;
    end

    always_ff @(posedge clk or posedge wb_rst_i) begin
        if (wb_rst_i) begin
            reg_result  <= 32'h0;
            reg_result1 <= 32'h0;
            overflow    <= 1'b0;
        end else begin
            reg_result  <= v0_dec;
            reg_result1 <= v1_dec;
            overflow    <= 1'b0;  // לא הכרחי בדה-קריפט
        end
    end

endmodule
