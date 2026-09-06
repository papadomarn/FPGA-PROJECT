module pi #(
    parameter int W = 64
) (
    input  logic [1599:0] state_i,
    output logic [1599:0] state_o
);

    typedef logic [4:0][4:0][W-1:0] box_t;

    box_t state_in;
    box_t result;

    localparam int PiRotate [5][5] = '{
        '{0, 3, 1, 4, 2},
        '{1, 4, 2, 0, 3},
        '{2, 0, 3, 1, 4},
        '{3, 1, 4, 2, 0},
        '{4, 2, 0, 3, 1}
    };

    // 1600-bit vector -> 5x5x64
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

    // PI
    always_comb begin
        for (int x = 0; x < 5; x++) begin
            for (int y = 0; y < 5; y++) begin
                result[x][y] =
                    state_in[PiRotate[x][y]][x];
            end
        end
    end

    // 5x5x64 -> 1600-bit vector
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