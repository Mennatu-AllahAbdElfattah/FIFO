module FIFO(FIFO_IF.DUT FIFO_if);

localparam FIFO_WIDTH     = FIFO_if.FIFO_WIDTH;
localparam FIFO_DEPTH     = FIFO_if.FIFO_DEPTH;
localparam max_fifo_addr  = $clog2(FIFO_DEPTH);

logic [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];
logic [max_fifo_addr-1:0] wr_ptr, rd_ptr;
logic [max_fifo_addr:0] count;
logic write_pir, read_Pir;

always @(posedge FIFO_if.clk or negedge FIFO_if.rst_n) begin
	if (!FIFO_if.rst_n) begin
		wr_ptr <= 0;
		FIFO_if.wr_ack <= 0;
		FIFO_if.overflow <= 0;	
	end
	else if (FIFO_if.wr_en && count < FIFO_DEPTH) begin
		mem[wr_ptr] <= FIFO_if.data_in;
		FIFO_if.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		FIFO_if.wr_ack <= 0; 
		if (FIFO_if.full & FIFO_if.wr_en)
			FIFO_if.overflow <= 1;
		else
			FIFO_if.overflow <= 0;
	end
end

always @(posedge FIFO_if.clk or negedge FIFO_if.rst_n) begin
	if (!FIFO_if.rst_n) begin
		rd_ptr <= 0;
		FIFO_if.underflow <= 0;
		FIFO_if.data_out <= 0;
	end
	else if (FIFO_if.rd_en && count != 0) begin
		FIFO_if.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
		//----------fixed the underflow signal from combinational to sequential
	end else begin
			if (FIFO_if.empty && FIFO_if.rd_en) 
				FIFO_if.underflow <= 1;
			else 
				FIFO_if.underflow <= 0;
	end
end

always @(posedge FIFO_if.clk or negedge FIFO_if.rst_n) begin
	if (!FIFO_if.rst_n) begin
		count <= 0;
	end
	else begin
		//-----fixing the counter at the pirioity cases
		if	( (({FIFO_if.wr_en, FIFO_if.rd_en} == 2'b10) && !FIFO_if.full) || write_pir)
			count <= count + 1;
		else if ( (({FIFO_if.wr_en, FIFO_if.rd_en} == 2'b01) && !FIFO_if.empty) || read_Pir)
			count <= count - 1;
	end
end 

assign FIFO_if.full = (count == FIFO_DEPTH)? 1 : 0;
assign FIFO_if.empty = (count == 0)? 1 : 0;
assign FIFO_if.almostfull = (count == FIFO_DEPTH-1)? 1 : 0; //---fixed almost FIFO_if.full to be only 1 more write not 2
assign FIFO_if.almostempty = (count == 1)? 1 : 0;
assign read_Pir = (FIFO_if.wr_en && FIFO_if.rd_en && FIFO_if.full);
assign write_pir = (FIFO_if.wr_en && FIFO_if.rd_en && FIFO_if.empty);

`ifdef SIM

  // Properties definitions 

  // empty property
  property p_empty;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (!count) |-> (FIFO_if.empty);
  endproperty

  // full property
  property p_full;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (count == FIFO_DEPTH) |-> (FIFO_if.full);
  endproperty

  // almostfull property
  property p_almostfull;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (count == FIFO_DEPTH-1) |-> (FIFO_if.almostfull);
  endproperty

  // almostempty property
  property p_almostempty;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (count == 1) |-> (FIFO_if.almostempty);
  endproperty

  // Pointer wrap-around
  property p_write_Wraparound;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (wr_ptr == FIFO_DEPTH-1 && (FIFO_if.wr_en && count < FIFO_DEPTH)) |=> (!wr_ptr[->1]);
  endproperty

  property p_read_Wraparound;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (rd_ptr == FIFO_DEPTH-1 && (FIFO_if.rd_en && count != 0)) |=> (!rd_ptr[->1]);
  endproperty

  property p_counter_Wraparound;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (count == FIFO_DEPTH && (({FIFO_if.wr_en, FIFO_if.rd_en} == 2'b10) && !FIFO_if.full) || write_pir) |=> (!count[->1]);
  endproperty

  property p_write_threshold;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (FIFO_if.wr_en && count < FIFO_DEPTH) |=> (!(wr_ptr > FIFO_DEPTH));
  endproperty

  property p_read_threshold;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      (FIFO_if.rd_en && count != 0) |=> (!(rd_ptr > FIFO_DEPTH));
  endproperty

  property p_counter_threshold;
    @(posedge FIFO_if.clk) disable iff (!FIFO_if.rst_n)
      ((({FIFO_if.wr_en, FIFO_if.rd_en} == 2'b10) && !FIFO_if.full) || write_pir) |=> (!(rd_ptr > FIFO_DEPTH));
  endproperty

  // Asserts and covers after properties

  assert property(p_empty)           else $error("ASSERTION FAILED: empty handling");
  cover  property(p_empty);

  assert property(p_full)            else $error("ASSERTION FAILED: full handling");
  cover  property(p_full);

  assert property(p_almostfull)      else $error("ASSERTION FAILED: almostfull handling");
  cover  property(p_almostfull);

  assert property(p_almostempty)     else $error("ASSERTION FAILED: almostempty handling");
  cover  property(p_almostempty);

  assert property(p_write_Wraparound) else $error("ASSERTION FAILED: write Wraparound handling");
  cover  property(p_write_Wraparound);

  assert property(p_read_Wraparound)  else $error("ASSERTION FAILED: read Wraparound handling");
  cover  property(p_read_Wraparound);

  assert property(p_counter_Wraparound) else $error("ASSERTION FAILED: counter Wraparound handling");
  cover  property(p_counter_Wraparound);

  assert property(p_write_threshold) else $error("ASSERTION FAILED: write threshold handling");
  cover  property(p_write_threshold);

  assert property(p_read_threshold)  else $error("ASSERTION FAILED: read threshold handling");
  cover  property(p_read_threshold);

  assert property(p_counter_threshold) else $error("ASSERTION FAILED: counter threshold handling");
  cover  property(p_counter_threshold);

`endif

endmodule
