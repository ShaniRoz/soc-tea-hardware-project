module wishbone_accelerator_tb;
    `include "wishbone_accelerator_tb_include.svh"

    logic [31:0] plaintext0, plaintext1;
    logic [31:0] cipher0, cipher1;
    logic [31:0] key0, key1, key2, key3;
    logic [31:0] result0, result1;

    always #5 wb_clk <= ~wb_clk;

    initial begin
        wb_clk = 0;
        wb_rst = 1;
        #100 wb_rst = 0;

        // הגדרת טקסטים וקלים
        plaintext0 = 32'h12345678;
        plaintext1 = 32'h9ABCDEF0;

        key0 = 32'hA56BABCD;
        key1 = 32'h0000FFFF;
        key2 = 32'hDEADBEEF;
        key3 = 32'h01234567;

        $display("== HW Encryption Test ==");

        // מצב: הצפנה (control = 0)
        wb_write(32'h18, 32'h00000000); #20; // REG_CTRL

        // כתיבת טקסט וקלים
        wb_write(32'h00, plaintext0);  #20; // REG_VIN0
        wb_write(32'h04, plaintext1);  #20; // REG_VIN1
        wb_write(32'h08, key0);        #20; // REG_KEY0
        wb_write(32'h0C, key1);        #20; // REG_KEY1
        wb_write(32'h10, key2);        #20; // REG_KEY2
        wb_write(32'h14, key3);        #20; // REG_KEY3

        // התחלת הצפנה
        wb_write(32'h1C, 32'h00000001); #20; // REG_START

        // המתנה לסיום הצפנה
        #500;

        // קריאה של תוצאות ההצפנה
        wb_read(32'h24);  #20; // REG_VOUT0
        result0 = wb_s2m_data;

        wb_read(32'h28);  #20; // REG_VOUT1
        result1 = wb_s2m_data;

        $display("Encrypted v0 = 0x%h", result0);
        $display("Encrypted v1 = 0x%h", result1);

        cipher0 = result0;
        cipher1 = result1;

        $display("== Encryption Complete ==");

        // השהיה להפרדה ברורה בגלים
        #100;

        $display("== HW Decryption Test ==");

        // מצב: פענוח (control = 1)
        wb_write(32'h18, 32'h00000001); #20; // REG_CTRL

        // כתיבת בלוקים מוצפנים
        wb_write(32'h00, cipher0);  #20; // REG_VIN0
        wb_write(32'h04, cipher1);  #20; // REG_VIN1
        wb_write(32'h08, key0);     #20; // REG_KEY0
        wb_write(32'h0C, key1);     #20; // REG_KEY1
        wb_write(32'h10, key2);     #20; // REG_KEY2
        wb_write(32'h14, key3);     #20; // REG_KEY3

        // התחלת פענוח
        wb_write(32'h1C, 32'h00000001); #20; // REG_START

        // המתנה לסיום פענוח
        #500;

        // קריאה של תוצאות הפענוח
        wb_read(32'h24);  #20; // REG_VOUT0
        result0 = wb_s2m_data;

        wb_read(32'h28);  #20; // REG_VOUT1
        result1 = wb_s2m_data;

        $display("Decrypted v0 = 0x%h", result0);
        $display("Decrypted v1 = 0x%h", result1);

        $display("== Decryption Complete ==");
        $display("== Test Complete ==");

        // הארכת זמן סימולציה להצגת גלים
        #1000;
        $finish;
    end

endmodule
