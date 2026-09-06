module keccak_f1600_tb;

  logic clk_i;
  logic rst_ni;
  logic start_i;

  logic [1599:0] state_i;
  logic [1599:0] state_o;

  logic busy_o;
  logic done_o;

  // DUT
  keccak_f1600 dut (
    .clk_i   (clk_i),
    .rst_ni  (rst_ni),
    .start_i (start_i),

    .state_i (state_i),

    .state_o (state_o),
    .busy_o  (busy_o),
    .done_o  (done_o)
  );


  // ============================================================
  // Clock: 100 MHz
  // Period = 10 ns
  // ============================================================

  initial begin
    clk_i = 1'b0;
  end

  always #5 clk_i = ~clk_i;


  // ============================================================
  // Debug: βλέπουμε τον round counter
  // ============================================================

  always @(posedge clk_i) begin

    if (busy_o) begin
      $display(
        "time=%0t ns  round=%0d  busy=%0b",
        $time,
        dut.round_q,
        busy_o
      );
    end

    if (done_o) begin
      $display("---------------------------------------");
      $display("DONE!");
      $display("time=%0t ns", $time);
      $display("---------------------------------------");
    end

  end


  // ============================================================
  // Main test
  // ============================================================

  initial begin

    // Initial values
    rst_ni  = 1'b0;
    start_i = 1'b0;
    state_i = '0;


    // ----------------------------------------------------------
    // Reset
    // ----------------------------------------------------------

    repeat (4) @(posedge clk_i);

    rst_ni = 1'b1;

    $display("---------------------------------------");
    $display("RESET RELEASED");
    $display("---------------------------------------");


    // Περίμενε δύο clock
    repeat (2) @(posedge clk_i);


    // ----------------------------------------------------------
    // TEST 1
    //
    // Keccak-f[1600] με αρχικό state = 0
    // ----------------------------------------------------------

    $display("START Keccak-f[1600]");
    $display("Input state = all zeros");

    state_i = '0;

    start_i = 1'b1;

    @(posedge clk_i);

    start_i = 1'b0;


    // ----------------------------------------------------------
    // Περιμένουμε μέχρι να ολοκληρωθούν οι 24 γύροι
    // ----------------------------------------------------------

    wait (done_o == 1'b1);

    #1;


    // ----------------------------------------------------------
    // Εκτύπωση τελικού αποτελέσματος
    // ανά 64-bit lane
    // ----------------------------------------------------------

    $display("");
    $display("FINAL KECCAK-f[1600] STATE");
    $display("---------------------------------------");

    for (int i = 0; i < 25; i++) begin

      $display(
        "lane[%0d] = %016h",
        i,
        state_o[i*64 +: 64]
      );

    end

    $display("---------------------------------------");


    // ----------------------------------------------------------
    // Basic check:
    // Το αποτέλεσμα ΔΕΝ πρέπει να είναι μηδέν
    // ----------------------------------------------------------

    if (state_o != '0)
      $display("PASS: Final state is not zero");
    else
      $display("FAIL: Final state is zero");


    #20;

    $finish;

  end

endmodule
