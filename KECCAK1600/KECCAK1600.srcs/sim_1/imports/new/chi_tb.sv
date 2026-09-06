module chi_tb;

  logic [1599:0] state_i;
  logic [1599:0] state_o;

  chi dut (
    .state_i(state_i),
    .state_o(state_o)
  );

  initial begin

    // TEST 1: όλα μηδέν
    state_i = '0;

    #10;

    $display("TEST 1: ZERO INPUT");

    for (int i = 0; i < 1600; i++) begin
      if (state_o[i] == 1'b1)
        $display("state_o[%0d] = 1", i);
    end

    // ----------------------------------------------------
    // TEST 2
    //
    // Θέλουμε:
    // A[0,0,0] = 0
    // A[1,0,0] = 0
    // A[2,0,0] = 1
    //
    // Για x=0:
    //
    // A'[0] = A[0] XOR ((NOT A[1]) AND A[2])
    //
    //       = 0 XOR ((NOT 0) AND 1)
    //       = 0 XOR (1 AND 1)
    //       = 1
    //
    // Άρα περιμένουμε να δημιουργηθεί νέο 1 στο A'[0,0,0]
    // ----------------------------------------------------

    state_i = '0;

    // A[2,0,0] = 1
    //
    // index = 64*(5*y + x) + z
    //       = 64*(0 + 2)
    //       = 128
    state_i[128] = 1'b1;

    #10;

    $display("TEST 2: A[2,0,0] = 1");

    for (int i = 0; i < 1600; i++) begin
      if (state_o[i] == 1'b1)
        $display("state_o[%0d] = 1", i);
    end

    #10;

    $finish;

  end

endmodule