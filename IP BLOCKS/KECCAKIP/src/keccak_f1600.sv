module keccak_f1600 (
    input  logic          clk_i,
    input  logic          rst_ni,
    input  logic          start_i,

    input  logic [1599:0] state_i,

    output logic [1599:0] state_o,
    output logic          busy_o,
    output logic          done_o
);

    // ============================================================
    // Internal registers/signals
    // ============================================================

    logic [1599:0] state_q;
    logic [1599:0] round_state;

    logic [4:0] round_q;


    // ============================================================
    // One combinational Keccak round
    //
    // state_q --> Theta --> Rho --> Pi --> Chi --> Iota
    //
    // round_q επιλέγει το Round Constant της Iota
    // ============================================================

    keccak_round_simple u_round (
        .state_i (state_q),
        .rnd_i   (round_q),
        .state_o (round_state)
    );


    // ============================================================
    // Sequential controller
    // ============================================================

    always_ff @(posedge clk_i or negedge rst_ni) begin

        if (!rst_ni) begin

            state_q <= '0;
            state_o <= '0;

            round_q <= 5'd0;

            busy_o  <= 1'b0;
            done_o  <= 1'b0;

        end else begin

            // done είναι pulse ενός clock
            done_o <= 1'b0;


            // ----------------------------------------------------
            // IDLE
            // ----------------------------------------------------

            if (!busy_o) begin

                if (start_i) begin

                    // Φορτώνουμε το αρχικό 1600-bit state
                    state_q <= state_i;

                    // Ο πρώτος γύρος θα είναι round 0
                    round_q <= 5'd0;

                    busy_o <= 1'b1;

                end

            end


            // ----------------------------------------------------
            // RUNNING
            // ----------------------------------------------------

            else begin

                // Αποθηκεύουμε το αποτέλεσμα του τρέχοντος round
                state_q <= round_state;


                // ------------------------------------------------
                // Αν μόλις εκτελέστηκε το round 23,
                // ολοκληρώθηκαν και οι 24 γύροι.
                // ------------------------------------------------

                if (round_q == 5'd23) begin

                    state_o <= round_state;

                    busy_o <= 1'b0;
                    done_o <= 1'b1;

                    round_q <= 5'd0;

                end

                else begin

                    // Επόμενος γύρος
                    round_q <= round_q + 5'd1;

                end

            end

        end

    end

endmodule
