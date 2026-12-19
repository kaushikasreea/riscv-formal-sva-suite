module rv32_formal_top (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        req_start,
    input  logic [31:0] req_addr,
    input  logic [31:0] req_wdata,
    input  logic [3:0]  req_wstrb,
    input  logic        mem_ready,
    input  logic        trap_in
);
    logic        mem_valid;
    logic [31:0] mem_addr;
    logic [31:0] mem_wdata;
    logic [3:0]  mem_wstrb;

    // Force reset active on cycle 0 for formal
    initial assume (!rst_n);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mem_valid <= 1'b0;
            mem_addr  <= 32'h0;
            mem_wdata <= 32'h0;
            mem_wstrb <= 4'h0;
        end else if (!mem_valid && req_start) begin
            mem_valid <= 1'b1;
            mem_addr  <= req_addr;
            mem_wdata <= req_wdata;
            mem_wstrb <= req_wstrb;
        end else if (mem_valid && mem_ready) begin
            mem_valid <= 1'b0;
        end
`ifdef SEED_BUG
        // Seeded bug: corrupts mem_addr while stalled under backpressure
        else if (mem_valid && !mem_ready) begin
            mem_addr  <= mem_addr + 32'h4;
        end
`endif
    end

    riscv_formal_props u_props (
        .clk        (clk),
        .rst_n      (rst_n),
        .mem_valid  (mem_valid),
        .mem_ready  (mem_ready),
        .mem_addr   (mem_addr),
        .mem_wdata  (mem_wdata),
        .mem_wstrb  (mem_wstrb),
        .x0_zero_ok (1'b1),
        .trap_taken (trap_in)
    );
endmodule
