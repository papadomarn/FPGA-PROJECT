module theta_tb;

  logic [1599:0] state_i;
  logic [1599:0] state_o;

  theta dut (
    .state_i(state_i),
    .state_o(state_o)
  );

  initial begin

    // Αρχικά όλα μηδέν
    state_i = '0;

    #10;

    $display("TEST 1: ZERO INPUT");
    $display("state_i = %h", state_i);
    $display("state_o = %h", state_o);

    // ----------------------------------------------------
    // TEST 2
    // Θέτουμε μόνο ένα bit του state σε 1
    // A[0][0][0] = 1
    // ----------------------------------------------------

    state_i = '0;
    state_i[0] = 1'b1;

    #10;

    $display("TEST 2: state_i[0] = 1");
    $display("state_o = %h", state_o);
    
    for (int i = 0; i < 1600; i++) begin
    if (state_o[i] == 1'b1)
        $display("state_o[%0d] = 1", i);
    end
    
    
    #10;

    $finish;

  end

endmodule