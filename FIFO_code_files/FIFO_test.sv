module FIFO_TB(FIFO_IF.TEST FIFO_if);

    // import nedded pkgs
    import transaction_pkg::*;
    import shared_types_pkg::*;

    FIFO_transaction stim_trans;

    initial begin
        stim_trans = new();
        FIFO_if.rst_n  = 0;
        FIFO_if.wr_en  = 0;
        FIFO_if.rd_en  = 0;
        FIFO_if.data_in = 0;

        @(negedge FIFO_if.clk);
        -> sample_ev;

        @(negedge FIFO_if.clk);
        repeat (1000) begin
            assert(stim_trans.randomize());
            FIFO_if.data_in = stim_trans.data_in;
            FIFO_if.wr_en   = stim_trans.wr_en;
            FIFO_if.rd_en   = stim_trans.rd_en;
            FIFO_if.rst_n   = stim_trans.rst_n;
            -> sample_ev;
            @(negedge FIFO_if.clk);
        end

        -> sample_ev;
        test_finished = 1;

        if (test_finished) 
            $display(">>> TB set test_finished at time %0t", $time);
    end

endmodule
