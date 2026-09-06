module iota #(
    parameter int W = 64
) (
    input  logic [1599:0] state_i,
    input  logic [4:0]    rnd_i,
    output logic [1599:0] state_o
);

    typedef logic [4:0][4:0][W-1:0] box_t;

    box_t state_in;
    box_t result;

    logic [63:0] round_constant;


    // ====================================================
    // Επιλογή Round Constant
    // ====================================================

    always_comb begin
        case (rnd_i)

            5'd0:  round_constant = 64'h0000_0000_0000_0001;
            5'd1:  round_constant = 64'h0000_0000_0000_8082;
            5'd2:  round_constant = 64'h8000_0000_0000_808A;
            5'd3:  round_constant = 64'h8000_0000_8000_8000;
            5'd4:  round_constant = 64'h0000_0000_0000_808B;
            5'd5:  round_constant = 64'h0000_0000_8000_0001;
            5'd6:  round_constant = 64'h8000_0000_8000_8081;
            5'd7:  round_constant = 64'h8000_0000_0000_8009;
            5'd8:  round_constant = 64'h0000_0000_0000_008A;
            5'd9:  round_constant = 64'h0000_0000_0000_0088;
            5'd10: round_constant = 64'h0000_0000_8000_8009;
            5'd11: round_constant = 64'h0000_0000_8000_000A;
            5'd12: round_constant = 64'h0000_0000_8000_808B;
            5'd13: round_constant = 64'h8000_0000_0000_008B;
            5'd14: round_constant = 64'h8000_0000_0000_8089;
            5'd15: round_constant = 64'h8000_0000_0000_8003;
            5'd16: round_constant = 64'h8000_0000_0000_8002;
            5'd17: round_constant = 64'h8000_0000_0000_0080;
            5'd18: round_constant = 64'h0000_0000_0000_800A;
            5'd19: round_constant = 64'h8000_0000_8000_000A;
            5'd20: round_constant = 64'h8000_0000_8000_8081;
            5'd21: round_constant = 64'h8000_0000_0000_8080;
            5'd22: round_constant = 64'h0000_0000_8000_0001;
            5'd23: round_constant = 64'h8000_0000_8000_8008;

            default:
                round_constant = 64'h0000_0000_0000_0000;

        endcase
    end


    // ====================================================
    // 1600-bit vector -> 5 x 5 x 64
    // ====================================================

    always_comb begin
        for (int y = 0; y < 5; y++) begin
            for (int x = 0; x < 5; x++) begin
                for (int z = 0; z < W; z++) begin

                    state_in[x][y][z] =
                        state_i[W*(5*y + x) + z];

                end
            end
        end
    end


    // ====================================================
    // IOTA
    // ====================================================

    always_comb begin

        // Όλο το state αρχικά παραμένει ίδιο
        result = state_in;

        // Μόνο το lane (0,0) αλλάζει
        result[0][0] =
            state_in[0][0] ^
            round_constant[W-1:0];

    end


    // ====================================================
    // 5 x 5 x 64 -> 1600-bit vector
    // ====================================================

    always_comb begin

        state_o = '0;

        for (int y = 0; y < 5; y++) begin
            for (int x = 0; x < 5; x++) begin
                for (int z = 0; z < W; z++) begin

                    state_o[W*(5*y + x) + z] =
                        result[x][y][z];

                end
            end
        end

    end

endmodule