module iota_tb;

  logic [1599:0] state_i;
  logic [4:0]    rnd_i;
  logic [1599:0] state_o;

  iota dut (
    .state_i(state_i),
    .rnd_i(rnd_i),
    .state_o(state_o)
  );

  initial begin

    // ====================================================
    // TEST 1
    // state = 0
    // round = 0
    //
    // RC[0] = 64'h0000_0000_0000_0001
    // ====================================================

    state_i = '0;
    rnd_i   = 5'd0;

    #10;

    $display("---------------------------------------");
    $display("TEST 1: state=0, round=0");
    $display("rnd_i = %0d", rnd_i);
    $display("state_o[63:0] = %016h", state_o[63:0]);

    if (state_o[63:0] == 64'h0000_0000_0000_0001)
      $display("PASS TEST 1");
    else
      $display("FAIL TEST 1");


    // ====================================================
    // TEST 2
    // state = 0
    // round = 1
    //
    // RC[1] = 64'h0000_0000_0000_8082
    // ====================================================

    state_i = '0;
    rnd_i   = 5'd1;

    #10;

    $display("---------------------------------------");
    $display("TEST 2: state=0, round=1");
    $display("rnd_i = %0d", rnd_i);
    $display("DUT rnd_i = %0d", dut.rnd_i);
    $display("state_o[63:0] = %016h", state_o[63:0]);

    for (int i = 0; i < 64; i++) begin
      if (state_o[i] == 1'b1)
        $display("state_o[%0d] = 1", i);
    end

    if (state_o[63:0] == 64'h0000_0000_0000_8082)
      $display("PASS TEST 2");
    else
      $display("FAIL TEST 2");


    // ====================================================
    // TEST 3
    //
    // state_i[0] = 1
    // round = 0
    //
    // RC[0] bit0 = 1
    // 1 XOR 1 = 0
    // ====================================================

    state_i = '0;
    state_i[0] = 1'b1;
    rnd_i = 5'd0;

    #10;

    $display("---------------------------------------");
    $display("TEST 3: state_i[0]=1, round=0");
    $display("state_o[63:0] = %016h", state_o[63:0]);

    if (state_o[0] == 1'b0)
      $display("PASS TEST 3: 1 XOR 1 = 0");
    else
      $display("FAIL TEST 3");

    $display("---------------------------------------");

    #10;
    $finish;

  end

endmodule