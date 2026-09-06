module keccak_round_simple (
    input  logic [1599:0] state_i,
    input  logic [4:0]    rnd_i,
    output logic [1599:0] state_o
);

    logic [1599:0] theta_o;
    logic [1599:0] rho_o;
    logic [1599:0] pi_o;
    logic [1599:0] chi_o;

    // THETA
    theta u_theta (
        .state_i(state_i),
        .state_o(theta_o)
    );

    // RHO
    rho u_rho (
        .state_i(theta_o),
        .state_o(rho_o)
    );

    // PI
    pi u_pi (
        .state_i(rho_o),
        .state_o(pi_o)
    );

    // CHI
    chi u_chi (
        .state_i(pi_o),
        .state_o(chi_o)
    );

    // IOTA
    iota u_iota (
        .state_i(chi_o),
        .rnd_i(rnd_i),
        .state_o(state_o)
    );

endmodule