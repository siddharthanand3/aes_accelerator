module tb_aes_round;
    // Inputs
    reg [127:0] state_in;
    reg [127:0] round_key;
    
    // Output
    wire [127:0] state_out;

    // Instantiate the AES Round
    aes_round uut (
        .state_in(state_in),
        .round_key(round_key),
        .state_out(state_out)
    );

    initial begin
        // Setup waveform dumping
        $dumpfile("round_wave.vcd");
        $dumpvars(0, tb_aes_round);

        // Test Vector: We will feed it a simple pattern to watch it scramble
        // state_in = 00 11 22 33 44 55 66 77 88 99 aa bb cc dd ee ff
        state_in = 128'h00112233445566778899aabbccddeeff;
        
        // Let's use a dummy round key of all 1s
        round_key = 128'h11111111111111111111111111111111;
        
        #10; // Wait for the combinational logic to propagate

        $finish;
    end
endmodule