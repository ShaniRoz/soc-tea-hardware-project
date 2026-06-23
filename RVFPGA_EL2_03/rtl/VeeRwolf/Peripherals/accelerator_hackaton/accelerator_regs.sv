`define REG_VIN0   8'h00
`define REG_VIN1   8'h04
`define REG_KEY0   8'h08
`define REG_KEY1   8'h0C
`define REG_KEY2   8'h10
`define REG_KEY3   8'h14
`define REG_CTRL   8'h18
`define REG_START  8'h1C
`define REG_DONE   8'h20
`define REG_VOUT0  8'h24
`define REG_VOUT1  8'h28

module accelerator_regs (
    input  logic         clk,
    input  logic         wb_rst_i,
    input  logic [7:0]   wb_addr_i,
    input  logic [31:0]  wb_dat_i,
    output logic [31:0]  wb_dat_o,
    input  logic         wb_we_i,
    input  logic         wb_re_i,

    input  logic         overflow,
    input  logic         done,
    output logic         start,
    output logic         decrypt_mode,
    output logic [31:0]  reg_vin0,
    output logic [31:0]  reg_vin1,
    output logic [31:0]  reg_vout0,
    output logic [31:0]  reg_vout1,
    output logic [31:0]  key0,
    output logic [31:0]  key1,
    output logic [31:0]  key2,
    output logic [31:0]  key3
);

    logic start_reg;
    logic decrypt_mode_reg;

    assign start = start_reg;
    assign decrypt_mode = decrypt_mode_reg;

    always_comb begin
        case (wb_addr_i)
            `REG_START: wb_dat_o = {31'b0, start_reg};
            `REG_DONE:  wb_dat_o = {31'b0, done};
            `REG_VIN0:  wb_dat_o = reg_vin0;
            `REG_VIN1:  wb_dat_o = reg_vin1;
            `REG_VOUT0: wb_dat_o = reg_vout0;
            `REG_VOUT1: wb_dat_o = reg_vout1;
            default:    wb_dat_o = 32'b0;
        endcase
    end

    always_ff @(posedge clk or posedge wb_rst_i) begin
        if (wb_rst_i) begin
            reg_vin0 <= 0;
            reg_vin1 <= 0;
            key0 <= 0;
            key1 <= 0;
            key2 <= 0;
            key3 <= 0;
            start_reg <= 0;
            decrypt_mode_reg <= 0;
        end else if (wb_we_i) begin
            case (wb_addr_i)
                `REG_VIN0: reg_vin0 <= wb_dat_i;
                `REG_VIN1: reg_vin1 <= wb_dat_i;
                `REG_KEY0: key0 <= wb_dat_i;
                `REG_KEY1: key1 <= wb_dat_i;
                `REG_KEY2: key2 <= wb_dat_i;
                `REG_KEY3: key3 <= wb_dat_i;
                `REG_CTRL: decrypt_mode_reg <= wb_dat_i[0];
                `REG_START: start_reg <= 1;
            endcase
        end else begin
            start_reg <= 0;
        end
    end

endmodule
