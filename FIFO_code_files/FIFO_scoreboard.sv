package scoreboard_pkg;

    // import needed pkgs
    import transaction_pkg::*;
    import shared_types_pkg::*;

    class FIFO_scoreboard;

        // variabls for ref_model
        parameter FIFO_WIDTH = 16;
        parameter FIFO_DEPTH = 8;

        logic [FIFO_WIDTH-1:0] data_out_ref;
        logic wr_ack_ref, overflow_ref, full_ref, empty_ref, almostempty_ref, almostfull_ref, underflow_ref;
        logic [FIFO_WIDTH-1:0] queue_ref[$];
        // logic write_pir, read_Pir;

        // ref_model_task
        task check_data(FIFO_transaction trans_chk);
            reference_model(trans_chk);
            if (data_out_ref == trans_chk.data_out) begin
                $display("Data Matched");
                correct_counter++;
            end else begin
                $display("Data Mismatched");
                $display(" Expected data_out: %0h, Actual data_out: %0h", 
                        data_out_ref, trans_chk.data_out);
                error_counter++;
            end
        endtask

        task reference_model(FIFO_transaction trans_chk);
            if (!trans_chk.rst_n) begin
                queue_ref.delete();
                full_ref        = 0;
                empty_ref       = 1;
                almostempty_ref = 0;
                almostfull_ref  = 0;
                underflow_ref   = 0;
                overflow_ref    = 0;
                wr_ack_ref      = 0;
                data_out_ref    = 0;
            end else begin
                fork
                    begin
                        if (trans_chk.wr_en && !full_ref)
                            queue_ref.push_back(trans_chk.data_in);
                    end

                    begin
                        if (trans_chk.rd_en && !empty_ref)
                            data_out_ref = queue_ref.pop_front();
                    end
                join

                // flags
                wr_ack_ref      = (!full_ref && trans_chk.wr_en) ? 1 : 0;
                full_ref        = (queue_ref.size() == FIFO_DEPTH);
                empty_ref       = (queue_ref.size() == 0);
                almostfull_ref  = (queue_ref.size() == FIFO_DEPTH-1);
                almostempty_ref = (queue_ref.size() == 1);

                // overflow / underflow
                overflow_ref    = (trans_chk.wr_en && full_ref);
                underflow_ref   = (trans_chk.rd_en && empty_ref); 
            end
        endtask

    endclass

endpackage
