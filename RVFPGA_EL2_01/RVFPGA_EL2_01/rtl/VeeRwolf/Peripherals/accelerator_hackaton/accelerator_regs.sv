// Register addresses
`define ACCELERATOR_REG_A          8'h00   // Cipher text part 0 (v0_enc)
`define ACCELERATOR_REG_B          8'h04   // Cipher text part 1 (v1_enc)
`define ACCELERATOR_REG_RESULT     8'h08   // Plaintext part 0 (v0_dec)
`define ACCELERATOR_REG_STATUS     8'h0C
`define ACCELERATOR_REG_KEY0       8'h10
`define ACCELERATOR_REG_KEY1       8'h14
`define ACCELERATOR_REG_KEY2       8'h18
`define ACCELERATOR_REG_KEY3       8'h1C
`define ACCELERATOR_REG_RESULT1    8'h20   // Plaintext part 1 (v1_dec)

module accelerator_regs
#(parameter SIM = 0)
(
    input  logic         clk,
    input  logic         wb_rst_i,
    input  logic [7:0]   wb_addr_i,
    input  logic [31:0]  wb_dat_i,
    output logic [31:0]  wb_dat_o,
    input  logic         wb_we_i,
    input  logic         wb_re_i,

    // User-defined interface
    input  logic         overflow,
    output logic [31:0]  reg_a,
    output logic [31:0]  reg_b,
    input  logic [31:0]  reg_result,
    input  logic [31:0]  reg_result1,
    output logic [31:0]  key0,
    output logic [31:0]  key1,
    output logic [31:0]  key2,
    output logic [31:0]  key3
);

    // Asynchronous read from registers
    always_comb begin
        case (wb_addr_i)
            `ACCELERATOR_REG_STATUS   : wb_dat_o = {31'h0, overflow};
            `ACCELERATOR_REG_A        : wb_dat_o = reg_a;
            `ACCELERATOR_REG_B        : wb_dat_o = reg_b;
            `ACCELERATOR_REG_RESULT   : wb_dat_o = reg_result;
            `ACCELERATOR_REG_RESULT1  : wb_dat_o = reg_result1;
            default                   : wb_dat_o = 32'b0;
        endcase
    end

    // Write logic and reset
    always_ff @(posedge clk or posedge wb_rst_i) begin
        if (wb_rst_i) begin
            reg_a <= 32'h0;
            reg_b <= 32'h0;
            key0  <= 32'h0;
            key1  <= 32'h0;
            key2  <= 32'h0;
            key3  <= 32'h0;
        end else if (wb_we_i) begin
            case (wb_addr_i)
                `ACCELERATOR_REG_A     : reg_a <= wb_dat_i;
                `ACCELERATOR_REG_B     : reg_b <= wb_dat_i;
                `ACCELERATOR_REG_KEY0  : key0  <= wb_dat_i;
                `ACCELERATOR_REG_KEY1  : key1  <= wb_dat_i;
                `ACCELERATOR_REG_KEY2  : key2  <= wb_dat_i;
                `ACCELERATOR_REG_KEY3  : key3  <= wb_dat_i;
            endcase
        end
    end

endmodule
