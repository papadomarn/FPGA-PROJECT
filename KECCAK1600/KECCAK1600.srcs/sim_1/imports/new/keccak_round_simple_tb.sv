module keccak_round_simple_tb;

  logic [1599:0] state_i;
  logic [4:0]    rnd_i;
  logic [1599:0] state_o;

  keccak_round_simple dut (
    .state_i(state_i),
    .rnd_i(rnd_i),
    .state_o(state_o)
  );

  initial begin

    // ====================================================
    // TEST 1
    // Όλα μηδέν, round 0
    // ====================================================

    state_i = '0;
    rnd_i   = 5'd0;

    #10;

    $display("---------------------------------------");
    $display("TEST 1: ZERO STATE, ROUND 0");
    $display("state_o[63:0] = %016h", state_o[63:0]);

    for (int i = 0; i < 1600; i++) begin
      if (state_o[i] == 1'b1)
        $display("state_o[%0d] = 1", i);
    end


    // ====================================================
    // TEST 2
    // Ένα μόνο bit στην είσοδο
    // state_i[0] = 1
    // round = 0
    // ====================================================

    state_i = '0;
    state_i[0] = 1'b1;
    rnd_i = 5'd0;

    #10;

    $display("---------------------------------------");
    $display("TEST 2: state_i[0] = 1, ROUND 0");
    $display("state_o[63:0] = %016h", state_o[63:0]);

    $display("Number of output bits = ");

    begin
      int count;
      count = 0;

      for (int i = 0; i < 1600; i++) begin
        if (state_o[i] == 1'b1) begin
          count++;
          $display("state_o[%0d] = 1", i);
        end
      end

      $display("Total ones = %0d", count);
    end


    // ====================================================
    // TEST 3
    // διαφορετικό round constant
    // ====================================================

    state_i = '0;
    rnd_i   = 5'd1;

    #10;

    $display("---------------------------------------");
    $display("TEST 3: ZERO STATE, ROUND 1");
    $display("state_o[63:0] = %016h", state_o[63:0]);

    $display("---------------------------------------");

    #10;
    $finish;

  end

endmodule