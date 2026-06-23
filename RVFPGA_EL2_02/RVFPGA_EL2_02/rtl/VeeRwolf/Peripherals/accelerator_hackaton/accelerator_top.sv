module accelerator_top (
    input  logic         wb_clk_i,
    input  logic         wb_rst_i,
    input  logic         wb_stb_i,
    input  logic [2:0]   wb_cti_i,
    input  logic [1:0]   wb_bte_i,
    input  logic         wb_cyc_i,
    input  logic [3:0]   wb_sel_i,
    input  logic         wb_we_i,
    input  logic [7:0]   wb_adr_i,
    input  logic [31:0]  wb_dat_i,
    output logic [31:0]  wb_dat_o,
    output logic         wb_ack_o,
    output logic         wb_err_o,
    output logic         wb_rty_o,
    output logic         int_o
);

    logic [7:0]   wb_adr_int;
    logic         we_o, re_o;
    logic [31:0]  wb_data_reg_out, wb_data_reg_in;

    logic [31:0]  reg_vin0, reg_vin1;
    logic [31:0]  key0, key1, key2, key3;
    logic [31:0]  reg_vout0, reg_vout1;
    logic         overflow, done, start, decrypt_mode;

    accelerator_wb wb_interface (
        .clk             (wb_clk_i),
        .wb_rst_i        (wb_rst_i),
        .wb_we_i         (wb_we_i),
        .wb_stb_i        (wb_stb_i),
        .wb_cti_i        (wb_cti_i),
        .wb_bte_i        (wb_bte_i),
        .wb_cyc_i        (wb_cyc_i),
        .wb_ack_o        (wb_ack_o),
        .wb_sel_i        (wb_sel_i),
        .wb_adr_i        (wb_adr_i),
        .wb_dat_i        (wb_dat_i),
        .wb_dat_o        (wb_dat_o),
        .wb_err_o        (wb_err_o),
        .wb_rty_o        (wb_rty_o),
        .wb_adr_reg      (wb_adr_int),
        .wb_data_reg_in  (wb_data_reg_in),
        .wb_data_reg_out (wb_data_reg_out),
        .we_o            (we_o),
        .re_o            (re_o)
    );

    accelerator_regs regs (
        .clk            (wb_clk_i),
        .wb_rst_i       (wb_rst_i),
        .wb_addr_i      (wb_adr_int),
        .wb_dat_i       (wb_data_reg_out),
        .wb_dat_o       (wb_data_reg_in),
        .wb_we_i        (we_o),
        .wb_re_i        (re_o),
        .overflow       (overflow),
        .done           (done),
        .start          (start),
        .decrypt_mode   (decrypt_mode),
        .reg_vin0       (reg_vin0),
        .reg_vin1       (reg_vin1),
        .reg_vout0      (reg_vout0),
        .reg_vout1      (reg_vout1),
        .key0           (key0),
        .key1           (key1),
        .key2           (key2),
        .key3           (key3)
    );

    accelerator_core core (
        .clk            (wb_clk_i),
        .wb_rst_i       (wb_rst_i),
        .reg_vin0       (reg_vin0),
        .reg_vin1       (reg_vin1),
        .key0           (key0),
        .key1           (key1),
        .key2           (key2),
        .key3           (key3),
        .overflow       (overflow),
        .done           (done),
        .reg_vout0      (reg_vout0),
        .reg_vout1      (reg_vout1),
        .start          (start),
        .decrypt_mode   (decrypt_mode)
    );

endmodule
