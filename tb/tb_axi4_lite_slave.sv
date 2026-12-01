module tb_axi4_lite_slave(
	logic ACLK,
  	logic ARESETn,
  
  	//READ channels
  	logic ARVALID,
 	logic ARREADY,
    logic [31:0] ARADDR,
    logic RVALID,
    logic RREADY,
    logic [31:0] RDATA,
  	logic [1:0] RRESP,

  	//WRITE channels
  	logic AWVAID,
  	logic AWREADY,
    logic [31:0] AWADDR,
    logic WVALID,
    logic WREADY,
    logic [31:0] WDATA,
    logic [3:0] WSTRB,
    logic BVALID,
    logic BREADY,
    logic [1:0] BRESP
);
  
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