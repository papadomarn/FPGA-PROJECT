module theta #(
    parameter int W = 64
) (
    input  logic [1599:0] state_i,
    output logic [1599:0] state_o
);

    // 5 x 5 lanes, κάθε lane έχει W=64 bits
    typedef logic [4:0][4:0][W-1:0] box_t;
    typedef logic [4:0][W-1:0] plane_t;

    box_t state_in;
    box_t result;

    plane_t c;
    plane_t d;

    // Μετατροπή 1600-bit vector -> 5x5x64 state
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

    // THETA
    always_comb begin

        // Υπολογισμός parity κάθε column
        for (int x = 0; x < 5; x++) begin
            c[x] =
                state_in[x][0] ^
                state_in[x][1] ^
                state_in[x][2] ^
                state_in[x][3] ^
                state_in[x][4];
        end

        // D[x,z] = C[x-1,z] XOR C[x+1,z-1]
        for (int x = 0; x < 5; x++) begin
            for (int z = 0; z < W; z++) begin
                int zm1;

                zm1 = (z == 0) ? W-1 : z-1;

                d[x][z] =
                    c[(x + 4) % 5][z] ^
                    c[(x + 1) % 5][zm1];
            end
        end

        // Νέο state
        for (int x = 0; x < 5; x++) begin
            for (int y = 0; y < 5; y++) begin
                result[x][y] =
                    state_in[x][y] ^ d[x];
            end
        end
    end

    // Μετατροπή 5x5x64 -> 1600-bit vector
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