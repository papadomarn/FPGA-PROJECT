// =====================================================================
// tuak_tb.sv  -- self-checking testbench for tuak_core
// Vectors: 3GPP TS 35.232 Test Set 1 (K=128-bit, KeccakIterations=1).
// Compile with the user's keccak files + tuak_core.sv.
// =====================================================================
`timescale 1ns/1ps

module tuak_tb;

    logic clk = 0, rst_n = 0, start = 0;
    logic [7:0]   inst;
    logic [255:0] topc, key;
    logic [127:0] rnd;
    logic [15:0]  amf;
    logic [47:0]  sqn;
    logic         use_rand, use_amf, use_sqn;
    logic [1599:0] outs;
    logic          busy, done;

    tuak_core #(.KEY_BITS(128), .ITER(1)) dut (
        .clk_i(clk), .rst_ni(rst_n), .start_i(start),
        .instance_i(inst), .topc_i(topc), .key_i(key),
        .rand_i(rnd), .amf_i(amf), .sqn_i(sqn),
        .use_rand_i(use_rand), .use_amf_i(use_amf), .use_sqn_i(use_sqn),
        .out_state_o(outs), .busy_o(busy), .done_o(done)
    );

    always #5 clk = ~clk;

    integer errors = 0;
    task automatic check(input [255:0] got, input [255:0] exp, input integer nbits, input string name);
        logic [255:0] m;
        begin
            m = (nbits==256) ? {256{1'b1}} : ((256'd1<<nbits)-1);
            if ((got & m) === (exp & m)) $display("  [PASS] %0s", name);
            else begin
                $display("  [FAIL] %0s got=%h exp=%h", name, got & m, exp & m);
                errors = errors + 1;
            end
        end
    endtask

    task automatic run();
        begin
            @(negedge clk); start = 1;
            @(negedge clk); start = 0;
            wait (done == 1);
            @(negedge clk);
        end
    endtask

    initial begin
        key     = {128'h0, 128'hABABABABABABABABABABABABABABABAB};
        rnd     = 128'h42424242424242424242424242424242;
        amf     = 16'hFFFF;
        sqn     = 48'h111111111111;

        repeat (3) @(negedge clk); rst_n = 1; @(negedge clk);

        // ---- Step 1: derive TOPc (instance=0, TOP in topc_i, no RAND/AMF/SQN) ----
        inst = 8'h00; use_rand = 0; use_amf = 0; use_sqn = 0;
        topc = {256{1'b0}} | 256'h5555555555555555555555555555555555555555555555555555555555555555;
        run();
        $display("TOPc derivation:");
        check(outs[255:0], 256'hBD04D9530E87513C5D837AC2AD954623A8E2330C115305A73EB45D1F40CCCBFF, 256, "TOPc");

        // capture TOPc for the f-functions
        topc = outs[255:0];

        // ---- Step 2: f1 (instance=0x08, RAND+AMF+SQN) ----
        inst = 8'h08; use_rand = 1; use_amf = 1; use_sqn = 1;
        run();
        $display("f1:");
        check(outs[63:0], 256'hF9A54E6AEAA8618D, 64, "MAC-A");

        // ---- Step 3: f2-f5 (instance=0x40, RAND only) ----
        inst = 8'h40; use_rand = 1; use_amf = 0; use_sqn = 0;
        run();
        $display("f2-f5:");
        check(outs[31:0],     256'h657ACD64, 32, "RES (f2)");
        check(outs[383:256],  256'hD71A1E5C6CAFFE986A26F783E5C78BE1, 128, "CK  (f3)");
        check(outs[639:512],  256'hBE849FA2564F869AECEE6F62D4337E72, 128, "IK  (f4)");
        check(outs[815:768],  256'h719F1E9B9054, 48, "AK  (f5)");

        if (errors == 0) $display("\nALL TUAK TEST VECTORS PASS");
        else             $display("\n%0d FAILURE(S)", errors);
        $finish;
    end

endmodule

