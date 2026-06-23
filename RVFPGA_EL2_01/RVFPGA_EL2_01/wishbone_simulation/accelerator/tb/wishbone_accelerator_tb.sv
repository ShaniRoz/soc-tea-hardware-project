module wishbone_accelerator_tb;
  `include "wishbone_accelerator_tb_include.svh"

  logic [31:0] cipher0, cipher1;
  logic [31:0] key0, key1, key2, key3;
  logic [31:0] result0, result1;

  always #5 wb_clk <= ~wb_clk;
  initial begin
    wb_clk = 0;
    wb_rst = 1;
    #100 wb_rst = 0;
  end

  initial begin
    $display("== HW Decryption Test ==");

    // Encrypted block (ciphertext) - from previous encrypt stage
    cipher0 = 32'hdcc2a8e0;
    cipher1 = 32'h03ee9876;

    // Matching key
    key0 = 32'hA56BABCD;
    key1 = 32'h0000FFFF;
    key2 = 32'hDEADBEEF;
    key3 = 32'h01234567;

    // Write inputs
    wb_write(32'h00, cipher0);  #20;
    wb_write(32'h04, cipher1);  #20;
    wb_write(32'h10, key0);     #20;
    wb_write(32'h14, key1);     #20;
    wb_write(32'h18, key2);     #20;
    wb_write(32'h1C, key3);     #20;

    // Wait for hardware decryption
    #100;

    // Read outputs (plaintext)
    wb_read(32'h08);   // v0
    wb_read(32'h20);   // v1

    $display("Decrypted v0 = 0x%h", result0);
    $display("Decrypted v1 = 0x%h", result1);
    $display("== Test Complete ==");
  end

endmodule
