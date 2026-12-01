module tb_axi4_lite_slave;
  logic ACLK;
  logic ARESETn;

  //READ channels
  logic ARVALID;
  logic ARREADY;
  logic [31:0] ARADDR;
  logic RVALID;
  logic RREADY;
  logic [31:0] RDATA;
  logic [1:0] RRESP;

  //WRITE channels
  logic AWVALID;
  logic AWREADY;
  logic [31:0] AWADDR;
  logic WVALID;
  logic WREADY;
  logic [31:0] WDATA;
  logic [3:0] WSTRB;
  logic BVALID;
  logic BREADY;
  logic [1:0] BRESP;

  axi4_lite_slave dut(
    .ACLK(ACLK),
    .ARESETn(ARESETn),
    
    .ARVALID(ARVALID),
    .ARREADY(ARREADY),
    .ARADDR(ARADDR),
    .RVALID(RVALID),
    .RREADY(RREADY),
    .RDATA(RDATA),
    .RRESP(RRESP),
    
    .AWVALID(AWVALID),
    .AWREADY(AWREADY),
    .AWADDR(AWADDR),
    .WVALID(WVALID),
    .WREADY(WREADY),
    .WDATA(WDATA),
    .WSTRB(WSTRB),
    .BVALID(BVALID),
    .BREADY(BREADY),
    .BRESP(BRESP)
  );
  
    initial begin
        ACLK = 0;
        forever #5 ACLK = ~ACLK;
    end
  
    initial begin
        ARESETn = 0;
        #20
        ARESETn = 1;
    end

    initial begin
        wait (ARESETn == 1);
        
        @(posedge ACLK);
        
        $display("Reset completed successfully");
        
        $finish;
    end
endmodule