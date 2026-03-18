module sub_bytes (
    input wire [127:0] state_in,
    output wire [127:0] state_out
);

    // Use a generate block to instantiate 16 S-Boxes simultaneously
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : sbox_loop
            aes_sbox sbox_inst (
                // Extract 8 bits at a time from the 128-bit input
                .in_byte(state_in[(i*8)+7 : i*8]),
                .out_byte(state_out[(i*8)+7 : i*8])
            );
        end
    endgenerate

endmodule