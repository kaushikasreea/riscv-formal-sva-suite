module riscv_formal_props (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        mem_valid,
    input  logic        mem_ready,
    input  logic [31:0] mem_addr,
    input  logic [31:0] mem_wdata,
    input  logic [3:0]  mem_wstrb,
    input  logic        x0_zero_ok,
    input  logic        trap_taken
);
    logic past_valid = 1'b0;
    always_ff @(posedge clk) begin
        past_valid <= 1'b1;
    end

    // Reset state sanity
    always_ff @(posedge clk) begin
        if (past_valid && !$past(rst_n)) begin
            assert (!mem_valid);
        end
    end

    // Bus handshake stability under backpressure
    always_ff @(posedge clk) begin
        if (past_valid && rst_n && $past(rst_n)) begin
            if ($past(mem_valid) && !$past(mem_ready)) begin
                assert (mem_valid);
                assert (mem_addr  == $past(mem_addr));
                assert (mem_wdata == $past(mem_wdata));
                assert (mem_wstrb == $past(mem_wstrb));
            end
        end
    end

    // Architectural invariants & cover targets
    always_ff @(posedge clk) begin
        if (rst_n) begin
            assert (x0_zero_ok);
            cover (mem_valid && mem_ready);
            cover (mem_valid && !mem_ready);
            cover (trap_taken);
        end
    end
endmodule
