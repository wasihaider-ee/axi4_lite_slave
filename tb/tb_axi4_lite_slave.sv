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
  
    task automatic read_register(
        input [31:0] address,
        input [31:0] expected_data
  );
    
        @(negedge ACLK);
        ARADDR = address;
        ARVALID = 1;
        RREADY = 0;
        
        do @(posedge ACLK);
        while (!ARREADY);
        
        @(negedge ACLK);
        ARVALID = 0;
        
        wait(RVALID == 1);
        
        #1;
        
        if (RDATA == expected_data && RRESP == 2'b00)
        $display("PASS: Address %h, Data %h", address, RDATA);
        else
        $display("FAIL: Address %h, Expected %h, Recieved %h, RESP %b", address, expected_data, RDATA, RRESP);
        
        @(negedge ACLK);
        RREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        RREADY = 0;
    
    endtask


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
    
    ARVALID = 0;
    ARADDR = 0;
    RREADY	= 0;
    
    AWVALID = 0;
    AWADDR = 0;
    WVALID	= 0;
    WDATA	= 0;
    WSTRB	= 0;
    BREADY	= 0;
    
    wait (ARESETn == 1);
    
    read_register(32'h00, 32'h00000000);
    read_register(32'h04, 32'h00000000);
    read_register(32'h08, 32'h00000001);
    read_register(32'h0C, 32'h00000000);

    $finish;
  end
  
endmodule