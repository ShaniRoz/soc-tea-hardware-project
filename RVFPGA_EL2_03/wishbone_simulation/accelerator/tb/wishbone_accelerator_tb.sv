module wishbone_accelerator_tb;
    `include "wishbone_accelerator_tb_include.svh"

    logic [31:0] encrypted0, encrypted1;
    logic [31:0] key0, key1, key2, key3;
    logic [31:0] result0, result1;
    logic [31:0] status;

    always #5 wb_clk <= ~wb_clk;

    initial begin
        wb_clk = 0;
        wb_rst = 1;
        #100 wb_rst = 0;

        $display("== HW Decryption Test ==");

        // Encrypted input (from software encryption)
        encrypted0 = 32'hDCC2A8E0;
        encrypted1 = 32'h03EE9876;

        // Keys
        key0 = 32'hA56BABCD;
        key1 = 32'h0000FFFF;
        key2 = 32'hDEADBEEF;
        key3 = 32'h01234567;

        // Write encrypted input and keys
        wb_write(32'h00, encrypted0); #20;
        wb_write(32'h04, encrypted1); #20;

        wb_write(32'h08, key0); #20;
        wb_write(32'h0C, key1); #20;
        wb_write(32'h10, key2); #20;
        wb_write(32'h14, key3); #20;

        // Set decryption mode
        wb_write(32'h18, 32'h1); #20;

        // Start decryption
        wb_write(32'h1C, 32'h1); #20;

        // Wait for done (direct polling)
        wb_read(32'h20);
        while (status[0] == 0) begin
            #10;
            wb_read(32'h20);
        end

        // Read decrypted results
        wb_read(32'h24); #20;
        wb_read(32'h28); #20;

        $display("Decrypted v0 = 0x%h", result0);
        $display("Decrypted v1 = 0x%h", result1);

        $display("== Test Complete ==");
        $stop;
    end

endmodule
