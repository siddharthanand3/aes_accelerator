module aes_final_round (
    input wire [127:0] state_in,
    input wire [127:0] round_key,
    output wire [127:0] state_out
);

    wire [127:0] after_sub_bytes;
    wire [127:0] after_shift_rows;

    // 1. Non-linear Substitution
    sub_bytes u_sub (
        .state_in(state_in), 
        .state_out(after_sub_bytes)
    );

    // 2. Row Shifting
    shift_rows u_shift (
        .state_in(after_sub_bytes), 
        .state_out(after_shift_rows)
    );

    // Notice: NO mix_columns module here! The data goes straight to the key addition.

    // 3. Final Key Addition
    add_round_key u_add (
        .state_in(after_shift_rows), 
        .round_key(round_key), 
        .state_out(state_out)
    );

endmodule