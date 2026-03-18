// Sub-module: Mixes a single 32-bit column (4 bytes)
module mix_single_column (
    input wire [31:0] col_in,
    output wire [31:0] col_out
);
    // Split the 32-bit input into 4 individual bytes
    wire [7:0] b0 = col_in[31:24];
    wire [7:0] b1 = col_in[23:16];
    wire [7:0] b2 = col_in[15:8];
    wire [7:0] b3 = col_in[7:0];

    // Hardware function to multiply by 2 in GF(2^8)
    function [7:0] xtime;
        input [7:0] x;
        begin
            // Left shift by 1. If the 8th bit is 1, XOR with 8'h1b
            xtime = (x[7]) ? ((x << 1) ^ 8'h1b) : (x << 1);
        end
    endfunction

    // Execute the matrix multiplication using XORs and our xtime function
    assign col_out[31:24] = xtime(b0) ^ xtime(b1) ^ b1 ^ b2 ^ b3;
    assign col_out[23:16] = b0 ^ xtime(b1) ^ xtime(b2) ^ b2 ^ b3;
    assign col_out[15:8]  = b0 ^ b1 ^ xtime(b2) ^ xtime(b3) ^ b3;
    assign col_out[7:0]   = xtime(b0) ^ b0 ^ b1 ^ b2 ^ xtime(b3);

endmodule

// Main module: Routes the full 128-bit state through 4 parallel column mixers
module mix_columns (
    input wire [127:0] state_in,
    output wire [127:0] state_out
);

    // Instantiate 4 copies of the single column mixer (one for each column)
    mix_single_column col0 (.col_in(state_in[127:96]), .col_out(state_out[127:96]));
    mix_single_column col1 (.col_in(state_in[95:64]),  .col_out(state_out[95:64]));
    mix_single_column col2 (.col_in(state_in[63:32]),  .col_out(state_out[63:32]));
    mix_single_column col3 (.col_in(state_in[31:0]),   .col_out(state_out[31:0]));

endmodule