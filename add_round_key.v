module add_round_key (
    input wire [127:0] state_in,
    input wire [127:0] round_key,
    output wire [127:0] state_out
);

    // Bitwise XOR between the data state and the secret round key
    assign state_out = state_in ^ round_key;

endmodule