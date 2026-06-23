module accelerator_core (
    input  logic         clk,
    input  logic         wb_rst_i,

    input  logic [31:0]  reg_vin0,
    input  logic [31:0]  reg_vin1,
    input  logic [31:0]  key0,
    input  logic [31:0]  key1,
    input  logic [31:0]  key2,
    input  logic [31:0]  key3,

    output logic         overflow,
    output logic         done,
    output logic [31:0]  reg_vout0,
    output logic [31:0]  reg_vout1,
    input  logic         start,
    input  logic         decrypt_mode
);

    typedef enum logic [1:0] {IDLE, PROCESS, DONE} state_t;
    state_t state;

    logic [31:0] v0, v1, sum;
    logic [31:0] v0_next, v1_next, sum_next;
    logic [5:0] counter;

    parameter [31:0] DELTA = 32'h9E3779B9;

    always_ff @(posedge clk or posedge wb_rst_i) begin
        if (wb_rst_i) begin
            state <= IDLE;
            v0 <= 0;
            v1 <= 0;
            sum <= 0;
            counter <= 0;
            reg_vout0 <= 0;
            reg_vout1 <= 0;
            done <= 0;
            overflow <= 0;
        end else begin
            case (state)
                IDLE: begin
                    if (start) begin
                        done <= 0;
                        v0 <= reg_vin0;
                        v1 <= reg_vin1;
                        sum <= decrypt_mode ? 32'hC6EF3720 : 0;
                        counter <= 0;
                        state <= PROCESS;
                    end
                end

                PROCESS: begin
                    if (decrypt_mode) begin
                        v1_next = v1 - (((v0 << 4) + key2) ^ (v0 + sum) ^ ((v0 >> 5) + key3));
                        v0_next = v0 - (((v1_next << 4) + key0) ^ (v1_next + sum) ^ ((v1_next >> 5) + key1));
                        sum_next = sum - DELTA;
                    end else begin
                        sum_next = sum + DELTA;
                        v0_next = v0 + (((v1 << 4) + key0) ^ (v1 + sum_next) ^ ((v1 >> 5) + key1));
                        v1_next = v1 + (((v0_next << 4) + key2) ^ (v0_next + sum_next) ^ ((v0_next >> 5) + key3));
                    end

                    v0 <= v0_next;
                    v1 <= v1_next;
                    sum <= sum_next;

                    if (counter == 31) begin
                        state <= DONE;
                    end else begin
                        counter <= counter + 1;
                    end
                end

                DONE: begin
                    reg_vout0 <= v0;
                    reg_vout1 <= v1;
                    done <= 1;
                    overflow <= 0;
                    // נשארים ב-DONE עד תחילת פעולה חדשה
                    if (start) begin
                        done <= 0;
                        state <= IDLE;
                    end
                end
            endcase
        end
    end

endmodule
