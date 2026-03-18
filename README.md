# AES-128 Hardware Cryptography Accelerator

A fully unrolled, high-throughput Advanced Encryption Standard (AES-128) hardware accelerator implemented in Verilog. This project translates complex Galois Field mathematics and non-linear cryptography into a cycle-accurate silicon datapath, successfully verified against official US Government NIST (FIPS-197) test vectors.

![NIST Verification Success](terminal_screenshot_name.png)
*(Note: Replace `terminal_screenshot_name.png` with the actual file name of your terminal screenshot)*

## 🚀 Key Specifications & Tech Stack
* **Algorithm:** AES-128 (128-bit Plaintext, 128-bit Cipher Key)
* **Architecture:** Fully unrolled 10-round datapath with parallel Key Expansion
* **Language:** Verilog (RTL)
* **Verification:** Icarus Verilog, GTKWave
* **Test Standard:** NIST FIPS-197 Appendix C.1

## 🧠 Architectural Breakdown

Instead of utilizing a general-purpose CPU to iteratively calculate the encryption over hundreds of clock cycles, this custom IP block is designed for maximum throughput using dedicated hardware stages.

### 1. The Core Datapath (The 10 Rounds)
The 128-bit plaintext is pushed through a 10-round assembly line. Rounds 1-9 perform four distinct mathematical transformations:
* **SubBytes (S-Box):** A 256-value Look-Up Table (LUT) that provides non-linear mathematical confusion. 16 S-Boxes are instantiated in parallel to process the entire 128-bit state instantly.
* **ShiftRows:** Zero-cycle hardwired routing that cyclically shifts the rows of the state matrix to provide diffusion.
* **MixColumns:** Galois Field $GF(2^8)$ matrix multiplication implemented via highly optimized XOR and conditional bit-shift logic.
* **AddRoundKey:** A 128-bit bitwise XOR linking the data to the expanded key schedule.
*(Note: As per the AES specification, Round 10 skips the MixColumns step to optimize performance).*

### 2. On-The-Fly Key Expansion
Instead of storing all 11 round keys in memory, the `key_expansion` module takes the single 128-bit master password and mathematically derives the required 1,408 bits of key data entirely in combinational logic using the `RotWord`, `SubWord`, and dynamic `Rcon` XOR transformations.

## 🔬 Verification & Waveforms

The core was verified using a custom testbench that feeds the engine the official NIST test vectors. 

![AES Single Round Waveform](single_round_waveform.png)
*Waveform demonstrating the 128-bit state matrix transforming through the SubBytes, ShiftRows, and MixColumns logic stages.*

## 💻 Quick Start Guide

To simulate and verify this design on your own local machine:

**1. Clone the repository:**
\`\`\`bash
git clone https://github.com/siddharthanand3/aes_accelerator.git
cd aes_accelerator
\`\`\`

**2. Compile the design using Icarus Verilog:**
\`\`\`bash
iverilog -o aes_final.out aes_sbox.v sub_bytes.v shift_rows.v mix_columns.v add_round_key.v key_expansion.v aes_round.v aes_final_round.v aes_top.v tb_aes_top.v
\`\`\`

**3. Run the automated NIST Testbench:**
\`\`\`bash
vvp aes_final.out
\`\`\`

**4. View the physical signal propagation:**
\`\`\`bash
gtkwave aes_final_wave.vcd
\`\`\`