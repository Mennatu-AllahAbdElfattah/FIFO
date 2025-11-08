module FIFO_SVA(FIFO_IF.SVA FIFO_if);

  // --- reset assertion 
  always_comb begin
    if (!FIFO_if.rst_n) begin
      assert final(FIFO_if.wr_ack == 0 && FIFO_if.overflow == 0 && FIFO_if.full == 0 && FIFO_if.empty == 1 && FIFO_if.almostempty == 0 && FIFO_if.almostfull == 0 && FIFO_if.underflow == 0)
        else $error("ASSERTION FAILED: Reset did not clear wr_ack %d, overflow %d, full %d, empty %d, almostempty %d, almostfull %d, underflow %d signals", 
                    FIFO_if.wr_ack, FIFO_if.overflow, FIFO_if.full, FIFO_if.empty, FIFO_if.almostempty, FIFO_if.almostfull, FIFO_if.underflow);
      cover final(FIFO_if.wr_ack == 0 && FIFO_if.overflow == 0 && FIFO_if.full == 0 && FIFO_if.empty == 1 && FIFO_if.almostempty == 0 && FIFO_if.almostfull == 0 && FIFO_if.underflow == 0);
    end
  end

  // --- properties
  property p_wr_ack;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (FIFO_if.wr_en && !FIFO_if.full) |=> (FIFO_if.wr_ack);
  endproperty

  property p_overflow;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (FIFO_if.wr_en && FIFO_if.full) |=> (FIFO_if.overflow);
  endproperty

  property p_underflow;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (FIFO_if.rd_en && FIFO_if.empty) |=> (FIFO_if.underflow);
  endproperty

  // --- asserts
  assert property(p_wr_ack)
    else $error("ASSERTION FAILED: wr_ack handling");

  assert property(p_overflow)
    else $error("ASSERTION FAILED: overflow handling");

  assert property(p_underflow)
    else $error("ASSERTION FAILED: underflow handling");

  // --- covers
  cover property(p_wr_ack);
  cover property(p_overflow);
  cover property(p_underflow);

endmodule
