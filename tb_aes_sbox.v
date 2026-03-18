module tb_aes_sbox;
    // Inputs to the module are registers
    reg [7:0] in_byte;
    // Outputs from the module are wires
    wire [7:0] out_byte;

    // Plug in the S-Box module
    aes_sbox uut (
        .in_byte(in_byte),
        .out_byte(out_byte)
    );

    initial begin
        // Tell the simulator to create a waveform file
        $dumpfile("sbox_wave.vcd");
        $dumpvars(0, tb_aes_sbox);

        // Test 1: Input 00 (Should output 63)
        in_byte = 8'h00;
        #10;

        // Test 2: Input 01 (Should output 7c)
        in_byte = 8'h01;
        #10;

        // Test 3: Input 0f (Should output 76)
        in_byte = 8'h0f;
        #10;

        // Test 4: Input 14 (Should output fa)
        in_byte = 8'h14;
        #10;

        $finish;
    end
endmodule