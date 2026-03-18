// -------------------------------------------------------------------------
// Sub-Module: Generates ONE new 128-bit round key from the previous one
// -------------------------------------------------------------------------
module key_expansion_round (
    input wire [127:0] key_in,
    input wire [7:0] rcon,
    output wire [127:0] key_out
);
    // Extract the 4 words (32 bits each) of the input key
    wire [31:0] w0 = key_in[127:96];
    wire [31:0] w1 = key_in[95:64];
    wire [31:0] w2 = key_in[63:32];
    wire [31:0] w3 = key_in[31:0];

    // Step 1: RotWord - Cyclic left shift of the 4 bytes in w3
    wire [31:0] rot_word = {w3[23:0], w3[31:24]};

    // Step 2: SubWord - Pass the rotated word through 4 S-Boxes
    wire [31:0] sub_word;
    aes_sbox sbox0 (.in_byte(rot_word[31:24]), .out_byte(sub_word[31:24]));
    aes_sbox sbox1 (.in_byte(rot_word[23:16]), .out_byte(sub_word[23:16]));
    aes_sbox sbox2 (.in_byte(rot_word[15:8]),  .out_byte(sub_word[15:8]));
    aes_sbox sbox3 (.in_byte(rot_word[7:0]),   .out_byte(sub_word[7:0]));

    // Step 3: Rcon & XOR Math
    // Only the most significant byte of SubWord is XORed with the Rcon value
    wire [31:0] rcon_word = {sub_word[31:24] ^ rcon, sub_word[23:0]};

    // Generate the 4 new words for this round
    wire [31:0] w4 = w0 ^ rcon_word;
    wire [31:0] w5 = w1 ^ w4;
    wire [31:0] w6 = w2 ^ w5;
    wire [31:0] w7 = w3 ^ w6;

    // Assemble the final 128-bit key out
    assign key_out = {w4, w5, w6, w7};

endmodule


// -------------------------------------------------------------------------
// Main Module: Generates all 11 keys (1408 bits total) instantly
// -------------------------------------------------------------------------
module key_expansion (
    input wire [127:0] key,
    // 11 keys * 128 bits = 1408 bits. 
    // Key 0 is [1407:1280], Key 10 is [127:0]
    output wire [1407:0] round_keys 
);

    // The first round key (k0) is just the original user password
    wire [127:0] k0 = key;
    wire [127:0] k1, k2, k3, k4, k5, k6, k7, k8, k9, k10;

    // Instantiate 10 expansion rounds with the mathematical Rcon constants
    key_expansion_round r1  (.key_in(k0), .rcon(8'h01), .key_out(k1));
    key_expansion_round r2  (.key_in(k1), .rcon(8'h02), .key_out(k2));
    key_expansion_round r3  (.key_in(k2), .rcon(8'h04), .key_out(k3));
    key_expansion_round r4  (.key_in(k3), .rcon(8'h08), .key_out(k4));
    key_expansion_round r5  (.key_in(k4), .rcon(8'h10), .key_out(k5));
    key_expansion_round r6  (.key_in(k5), .rcon(8'h20), .key_out(k6));
    key_expansion_round r7  (.key_in(k6), .rcon(8'h40), .key_out(k7));
    key_expansion_round r8  (.key_in(k7), .rcon(8'h80), .key_out(k8));
    key_expansion_round r9  (.key_in(k8), .rcon(8'h1b), .key_out(k9));
    key_expansion_round r10 (.key_in(k9), .rcon(8'h36), .key_out(k10));

    // Stitch all 11 keys into the massive output bus
    assign round_keys = {k0, k1, k2, k3, k4, k5, k6, k7, k8, k9, k10};

endmodule