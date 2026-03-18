module tb_aes_top;

    // Inputs to the chip
    reg [127:0] plaintext;
    reg [127:0] master_key;

    // Output from the chip
    wire [127:0] ciphertext;

    // The Official NIST Expected Ciphertext
    // We use this to automatically check if our chip did the math right
    reg [127:0] expected_ciphertext;

    // Instantiate the Top-Level Wrapper
    aes_top uut (
        .plaintext(plaintext),
        .master_key(master_key),
        .ciphertext(ciphertext)
    );

    initial begin
        // Setup waveform dumping for GTKWave
        $dumpfile("aes_final_wave.vcd");
        $dumpvars(0, tb_aes_top);

        $display("\n========================================================");
        $display("   STARTING AES-128 HARDWARE ACCELERATOR TESTBENCH      ");
        $display("========================================================\n");

        // ---------------------------------------------------------------------
        // OFFICIAL NIST TEST VECTOR (Appendix C.1 of FIPS-197)
        // ---------------------------------------------------------------------
        master_key          = 128'h000102030405060708090a0b0c0d0e0f;
        plaintext           = 128'h00112233445566778899aabbccddeeff;
        expected_ciphertext = 128'h69c4e0d86a7b0430d8cdb78070b4c55a;

        $display("INPUT PLAINTEXT:  %h", plaintext);
        $display("MASTER PASSWORD:  %h", master_key);
        
        // Wait for the combinational logic to ripple through all 10 rounds
        #20; 

        $display("\nEXPECTED RESULT:  %h", expected_ciphertext);
        $display("ACTUAL CHIP OUT:  %h", ciphertext);

        // The Automated Check
        $display("\n--------------------------------------------------------");
        if (ciphertext === expected_ciphertext) begin
            $display("   [SUCCESS] NIST TEST VECTOR PASSED! YOU DID IT!       ");
        end else begin
            $display("   [FAILED] THE CIPHERTEXT DOES NOT MATCH!              ");
        end
        $display("--------------------------------------------------------\n");

        $finish;
    end

endmodule