// =====================================================================
// tuak_core.sv
// TUAK (3GPP TS 35.231) wrapper around the existing keccak_f1600 core.
//
// Verified bit-exact against 3GPP TS 35.232 Test Set 1 (TOPc, f1 MAC-A,
// f2 RES, f3 CK, f4 IK, f5 AK) through a Python reference built on the
// same permutation.
//
// Convention note (important):
//   TUAK's reference C stores every field into the 200-byte state with
//   REVERSED byte order (PUSH_DATA "reversed order of bytes"), and the
//   keccak_f1600 1600-bit vector uses index n = 64*(5y+x)+z, i.e. byte j
//   of the state occupies state[8*j +: 8] (little-endian packing).
//   These two reversals CANCEL. Therefore, if every field port carries
//   its natural big-endian value (e.g. topc_i[255:248] = first hex byte),
//   each field maps to a single contiguous slice of the state with no
//   reversal in RTL. All the slices below were checked against the
//   official assembled "IN when computing f1" state.
//
// Field byte offsets (from the TUAK reference C, 8-bit variant):
//   TOPc  bytes 0..31   -> bits   0 +:256
//   INST  byte  32      -> bits 256 +:8
//   ALGO  bytes 33..39  -> bits 264 +:56   ("TUAK1.0")
//   RAND  bytes 40..55  -> bits 320 +:128
//   AMF   bytes 56..57  -> bits 448 +:16   (f1/f1* only)
//   SQN   bytes 58..63  -> bits 464 +:48   (f1/f1* only)
//   KEY   byte  64..    -> bits 512 +:128/256
//   PAD   byte  96=0x1F -> bits 768 +:8    (multi-rate pad start)
//   PAD   byte 135=0x80 -> bits1080 +:8    (final pad bit 1087)
//   bits 1088..1599 = capacity = 0
// =====================================================================

module tuak_core #(
    parameter int KEY_BITS = 128,   // 128 or 256
    parameter int ITER     = 1      // KeccakIterations: OUT = Pi^ITER(IN), 1 or 2
) (
    input  logic          clk_i,
    input  logic          rst_ni,
    input  logic          start_i,

    // INSTANCE byte. For TS 35.232 Test Set 1: 8'h08 (f1), 8'h40 (f2-f5),
    // 8'h00 (TOPc derivation). See tuak_instance() helper in tuak_pkg.
    input  logic [7:0]    instance_i,

    // TOPc for the f-functions, or TOP for the TOPc-derivation call.
    input  logic [255:0]  topc_i,

    // Subscriber key K (natural value; only the low KEY_BITS are used).
    input  logic [255:0]  key_i,

    input  logic [127:0]  rand_i,
    input  logic [15:0]   amf_i,
    input  logic [47:0]   sqn_i,
    input  logic          use_rand_i, // 1 for all f-functions, 0 for TOPc derivation
    input  logic          use_amf_i,  // 1 for f1/f1*, 0 for f2-f5 and TOPc
    input  logic          use_sqn_i,  // 1 for f1/f1*, 0 for f2-f5 and TOPc

    output logic [1599:0] out_state_o, // full output state; slice outputs below
    output logic          busy_o,
    output logic          done_o
);

    // "TUAK1.0" = 0x54 0x55 0x41 0x4b 0x31 0x2e 0x30
    localparam logic [55:0] ALGONAME = 56'h5455414b312e30;

    // ---------------------------------------------------------------
    // Combinational assembly of the 1600-bit input state
    // ---------------------------------------------------------------
    logic [1599:0] in_state;

    always_comb begin
        in_state              = '0;
        in_state[0   +: 256]  = topc_i;        // TOPc (or TOP)
        in_state[256 +: 8]    = instance_i;    // INSTANCE
        in_state[264 +: 56]   = ALGONAME;      // ALGONAME
        if (use_rand_i) in_state[320 +: 128] = rand_i;  // RAND (0 for TOPc)
        if (use_amf_i) in_state[448 +: 16] = amf_i;
        if (use_sqn_i) in_state[464 +: 48] = sqn_i;
        if (KEY_BITS == 256)
            in_state[512 +: 256] = key_i;
        else
            in_state[512 +: 128] = key_i[127:0];
        in_state[768  +: 8]   = 8'h1F;         // pad start (bits 768..772)
        in_state[1080 +: 8]   = 8'h80;         // final pad bit (1087)
    end

    // ---------------------------------------------------------------
    // Permutation instance (the user's existing core) + iteration FSM
    // ---------------------------------------------------------------
    logic [1599:0] kin;
    logic [1599:0] k_out;
    logic          k_start, k_busy, k_done;

    keccak_f1600 u_perm (
        .clk_i   (clk_i),
        .rst_ni  (rst_ni),
        .start_i (k_start),
        .state_i (kin),
        .state_o (k_out),
        .busy_o  (k_busy),
        .done_o  (k_done)
    );

    typedef enum logic [1:0] {IDLE, WAIT} state_e;
    state_e      st_q;
    logic [2:0]  iter_q;

    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            st_q        <= IDLE;
            k_start     <= 1'b0;
            busy_o      <= 1'b0;
            done_o      <= 1'b0;
            iter_q      <= '0;
            kin         <= '0;
            out_state_o <= '0;
        end else begin
            k_start <= 1'b0;   // start is a 1-cycle pulse
            done_o  <= 1'b0;   // done is a 1-cycle pulse

            case (st_q)
                IDLE: begin
                    if (start_i) begin
                        kin     <= in_state;
                        k_start <= 1'b1;
                        busy_o  <= 1'b1;
                        iter_q  <= 3'd1;
                        st_q    <= WAIT;
                    end
                end

                WAIT: begin
                    if (k_done) begin
                        if (iter_q < ITER[2:0]) begin
                            kin     <= k_out;     // feed back for Pi^2
                            k_start <= 1'b1;
                            iter_q  <= iter_q + 3'd1;
                            st_q    <= WAIT;
                        end else begin
                            out_state_o <= k_out;
                            busy_o      <= 1'b0;
                            done_o      <= 1'b1;
                            st_q        <= IDLE;
                        end
                    end
                end

                default: st_q <= IDLE;
            endcase
        end
    end

    // ---------------------------------------------------------------
    // Output extraction (slices of out_state_o). Lengths per INSTANCE:
    //   TOPc    = out_state_o[255:0]
    //   MAC-A   = out_state_o[ 63:0]   (64-bit)  / [127:0] / [255:0]
    //   RES     = out_state_o[ 31:0]   (32-bit)  / [63:0]  / ...
    //   CK      = out_state_o[383:256] (128-bit) / [511:256] (256-bit)
    //   IK      = out_state_o[639:512] (128-bit) / [767:512] (256-bit)
    //   AK (f5) = out_state_o[815:768] (48-bit)
    // ---------------------------------------------------------------

endmodule

