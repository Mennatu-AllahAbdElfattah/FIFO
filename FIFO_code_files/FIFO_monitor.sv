module FIFO_MON(FIFO_IF.MON FIFO_if);

    // --- importing needed packages
    import cover_pkg::*;
    import transaction_pkg::*;
    import scoreboard_pkg::*;
    import shared_types_pkg::*;

    // --- giving handles
    FIFO_transaction trans;
    FIFO_scoreboard sb;
    FIFO_coverage cov;

    // --- initial block
    initial begin
        // creating objects
        trans = new();
        sb = new();
        cov = new();

        forever begin
            @(sample_ev);
            @(negedge FIFO_if.clk);

            // updating transaction signals
            trans.rst_n        = FIFO_if.rst_n;
            trans.data_in      = FIFO_if.data_in;
            trans.wr_en        = FIFO_if.wr_en;
            trans.rd_en        = FIFO_if.rd_en;
            trans.data_out     = FIFO_if.data_out;
            trans.wr_ack       = FIFO_if.wr_ack;
            trans.overflow     = FIFO_if.overflow;
            trans.full         = FIFO_if.full;
            trans.empty        = FIFO_if.empty;
            trans.almostempty  = FIFO_if.almostempty;
            trans.almostfull   = FIFO_if.almostfull;
            trans.underflow    = FIFO_if.underflow;

            // fork-join for parallel processes
            fork
                // process 1: coverage
                begin
                    cov.sample_data(trans);
                end

                // process 2: scoreboard check
                begin
                    sb.check_data(trans);
                end
            join

            // finish check
            if (test_finished) begin
                $display("The test has been finished. Correct count = %0d , Error count = %0d",
                         correct_counter, error_counter);
                $finish;
            end
        end
    end

endmodule
