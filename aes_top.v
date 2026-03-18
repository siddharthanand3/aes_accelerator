module aes_top (
    input wire [127:0] plaintext,
    input wire [127:0] master_key,
    output wire [127:0] ciphertext
);

    // -------------------------------------------------------------------------
    // 1. GENERATE THE KEYS
    // -------------------------------------------------------------------------
    wire [1407:0] all_round_keys;
    
    key_expansion u_key_exp (
        .key(master_key),
        .round_keys(all_round_keys)
    );

    // Slice the massive 1408-bit bus into the 11 individual 128-bit keys
    wire [127:0] k0  = all_round_keys[1407:1280];
    wire [127:0] k1  = all_round_keys[1279:1152];
    wire [127:0] k2  = all_round_keys[1151:1024];
    wire [127:0] k3  = all_round_keys[1023:896];
    wire [127:0] k4  = all_round_keys[895:768];
    wire [127:0] k5  = all_round_keys[767:640];
    wire [127:0] k6  = all_round_keys[639:512];
    wire [127:0] k7  = all_round_keys[511:384];
    wire [127:0] k8  = all_round_keys[383:256];
    wire [127:0] k9  = all_round_keys[255:128];
    wire [127:0] k10 = all_round_keys[127:0];

    // -------------------------------------------------------------------------
    // 2. THE DATAPATH (The 10-Round Meat Grinder)
    // -------------------------------------------------------------------------
    
    // Wires to hold the data as it travels between rounds
    wire [127:0] state0, state1, state2, state3, state4, state5, state6, state7, state8, state9;

    // Initial Step: XOR the raw plaintext with the raw master key (k0)
    assign state0 = plaintext ^ k0;

    // Rounds 1 through 9 (Standard Rounds)
    aes_round r1 (.state_in(state0), .round_key(k1), .state_out(state1));
    aes_round r2 (.state_in(state1), .round_key(k2), .state_out(state2));
    aes_round r3 (.state_in(state2), .round_key(k3), .state_out(state3));
    aes_round r4 (.state_in(state3), .round_key(k4), .state_out(state4));
    aes_round r5 (.state_in(state4), .round_key(k5), .state_out(state5));
    aes_round r6 (.state_in(state5), .round_key(k6), .state_out(state6));
    aes_round r7 (.state_in(state6), .round_key(k7), .state_out(state7));
    aes_round r8 (.state_in(state7), .round_key(k8), .state_out(state8));
    aes_round r9 (.state_in(state8), .round_key(k9), .state_out(state9));

    // Round 10 (Special Final Round - No MixColumns)
    aes_final_round r10 (
        .state_in(state9), 
        .round_key(k10), 
        .state_out(ciphertext) // The output of round 10 is our final scrambled result!
    );

endmodule