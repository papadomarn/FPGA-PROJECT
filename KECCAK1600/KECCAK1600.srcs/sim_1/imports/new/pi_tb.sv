module pi_tb;

  logic [1599:0] state_i;
  logic [1599:0] state_o;

  pi dut (
    .state_i(state_i),
    .state_o(state_o)
  );

  initial begin

    // TEST 1: όλα μηδέν
    state_i = '0;

    #10;

    $display("TEST 1: ZERO INPUT");
    $display("state_o = %h", state_o);

    // TEST 2:
    // Βάζουμε ένα μόνο bit:
    // A[1][0][0] = 1
    //
    // index = 64*(5*y + x) + z
    //       = 64*(5*0 + 1) + 0
    //       = 64
    state_i = '0;
    state_i[64] = 1'b1;

    #10;

    $display("TEST 2: state_i[64] = 1");

    for (int i = 0; i < 1600; i++) begin
      if (state_o[i] == 1'b1)
        $display("state_o[%0d] = 1", i);
    end

    #10;

    $finish;

  end

endmodule