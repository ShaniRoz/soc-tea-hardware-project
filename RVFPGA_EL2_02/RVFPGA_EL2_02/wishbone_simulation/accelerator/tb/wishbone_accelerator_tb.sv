module wishbone_accelerator_tb;
    `include "wishbone_accelerator_tb_include.svh"

    logic [31:0] plaintext0, plaintext1;
    logic [31:0] key0, key1, key2, key3;
    logic [31:0] result0, result1;
    logic [31:0] status;

    always #5 wb_clk <= ~wb_clk;

    initial begin
        wb_clk = 0;
        wb_rst = 1;
        #100 wb_rst = 0;

        $display("== HW Encryption Test ==");

        // Plaintext
        plaintext0 = 32'h12345678;
        plaintext1 = 32'h9ABCDEF0;

        // Keys
        key0 = 32'hA56BABCD;
        key1 = 32'h0000FFFF;
        key2 = 32'hDEADBEEF;
        key3 = 32'h01234567;

        // Write plaintext and keys
        wb_write(32'h00, plaintext0); #20;
        wb_write(32'h04, plaintext1); #20;

        wb_write(32'h08, key0); #20;
        wb_write(32'h0C, key1); #20;
        wb_write(32'h10, key2); #20;
        wb_write(32'h14, key3); #20;

        // Set encryption mode
        wb_write(32'h18, 32'h0); #20;

        // Start encryption
        wb_write(32'h1C, 32'h1); #20;

        // Wait for done without task
        wb_read(32'h20);
        while (status[0] == 0) begin
            #10;
         wb_read(32'h20);
        end

        // Read encrypted results
        wb_read(32'h24); #20;
        wb_read(32'h28); #20;

        $display("Encrypted v0 = 0x%h", result0);
        $display("Encrypted v1 = 0x%h", result1);

        $display("== Encryption Test Complete ==");
        $stop;
    end

endmodule
