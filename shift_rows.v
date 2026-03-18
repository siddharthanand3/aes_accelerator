module shift_rows (
    input wire [127:0] state_in,
    output wire [127:0] state_out
);

    // The 128-bit state is broken down into 16 bytes.
    // In AES standard format, Byte 0 (B0) is the most significant byte [127:120]
    // and Byte 15 (B15) is the least significant byte [7:0].
    
    // We construct the 128-bit state_out by manually re-arranging the byte slices.
    assign state_out = {
        // Column 0
        state_in[127:120], // B0  (Row 0, Shift 0)
        state_in[87:80],   // B5  (Row 1, Shift 1)
        state_in[47:40],   // B10 (Row 2, Shift 2)
        state_in[7:0],     // B15 (Row 3, Shift 3)
        
        // Column 1
        state_in[95:88],   // B4  (Row 0, Shift 0)
        state_in[55:48],   // B9  (Row 1, Shift 1)
        state_in[15:8],    // B14 (Row 2, Shift 2)
        state_in[103:96],  // B3  (Row 3, Shift 3)
        
        // Column 2
        state_in[63:56],   // B8  (Row 0, Shift 0)
        state_in[23:16],   // B13 (Row 1, Shift 1)
        state_in[111:104], // B2  (Row 2, Shift 2)
        state_in[71:64],   // B7  (Row 3, Shift 3)
        
        // Column 3
        state_in[31:24],   // B12 (Row 0, Shift 0)
        state_in[119:112], // B1  (Row 1, Shift 1)
        state_in[79:72],   // B6  (Row 2, Shift 2)
        state_in[39:32]    // B11 (Row 3, Shift 3)
    };

endmodule