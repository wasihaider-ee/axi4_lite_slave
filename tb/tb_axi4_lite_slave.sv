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
        input [31:0] expected_data,
        input [1:0]  expected_resp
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
        
        if (RDATA == expected_data && RRESP == expected_resp)
            $display("PASS: Address %h, Data %h, RRESP %b", address, RDATA, RRESP);
        else
            $display("FAIL: Address %h, Expected %h, RESP %b, Recieved %h, RESP %b", address, expected_data, expected_resp, RDATA, RRESP);
        
        @(negedge ACLK);
        RREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        RREADY = 0;

    endtask

    task automatic write_register(
        input [31:0] address,
        input [31:0] write_data,
        input [3:0] write_strb,
        input [1:0] expected_resp
    );
        
        @(negedge ACLK);
        AWADDR = address;
        AWVALID = 1;
        
        WDATA	= write_data;
        WSTRB	= write_strb;
        WVALID	= 1;
        
        do @(posedge ACLK);
        while (!(AWREADY && WREADY));
        
        @(negedge ACLK);
        AWVALID = 0;
        WVALID	= 0;
        
        wait(BVALID == 1);
        
        #1;
        
        if (BRESP == expected_resp)
            $display("PASS: Address %h, Data %h, BRESP %b", address, write_data, BRESP);
        else
            $display("FAIL: Address %h, Expected BRESP %b, Recieved BRESP %b", address, BRESP, expected_resp);
        
        @(negedge ACLK);
        BREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        BREADY = 0;
        
    endtask

    task automatic write_aw_first(
        input [31:0] address,
        input [31:0] write_data
    );
        
        @(negedge ACLK);
        AWADDR = address;
        AWVALID = 1;
        
        do @(posedge ACLK);
        while (!AWREADY);
        
        @(negedge ACLK);
        AWVALID = 0;
        
        repeat (2) @(negedge ACLK);
        WDATA = write_data;
        WSTRB = 4'b1111;
        WVALID = 1;

        do @(posedge ACLK);
        while (!WREADY);

        @(negedge ACLK);
        WVALID = 0;

        wait(BVALID == 1);
        
        #1;
        
        if (BRESP == 2'b00)
            $display("PASS: AW-first write, Address %h", address);
        else
            $display("FAIL: AW-first write, BRESP %b", BRESP);
        
        @(negedge ACLK);
        BREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        BREADY = 0;
        
    endtask

    task automatic write_w_first(
        input [31:0] address,
        input [31:0] write_data
    );
        
        @(negedge ACLK);
        WDATA = write_data;
        WSTRB = 4'b1111;
        WVALID = 1;
        
        do @(posedge ACLK);
        while (!WREADY);
        
        @(negedge ACLK);
        WVALID = 0;
        
        repeat (2) @(negedge ACLK);
        AWADDR = address;
        AWVALID = 1;

        do @(posedge ACLK);
        while (!AWREADY);

        @(negedge ACLK);
        AWVALID = 0;

        wait(BVALID == 1);
        
        #1;
        
        if (BRESP == 2'b00)
            $display("PASS: W-first write, Address %h", address);
        else
            $display("FAIL: W-first write, BRESP %b", BRESP);
        
        @(negedge ACLK);
        BREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        BREADY = 0;
        
    endtask

    task automatic write_backpressure_test;
        
        @(negedge ACLK);
        AWADDR = 32'h00;
        AWVALID = 1;
        
        WDATA	= 32'hABCDEF12;
        WSTRB	= 4'b1111;
        WVALID	= 1;
        
        do @(posedge ACLK);
        while (!(AWREADY && WREADY));
        
        @(negedge ACLK);
        AWVALID = 0;
        WVALID	= 0;
        
        BREADY = 0;
        wait(BVALID == 1);
        
        #1;
        
        repeat (3) begin
            @(posedge ACLK);
            #1;

            if (BVALID !== 1'b1 || BRESP !== 2'b00)
                $display("FAIL: Write response changed during backpressure");
            else
                $display("PASS: Write response remained stable");
        end

        @(negedge ACLK);
        BREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        BREADY = 0;
        
        $display("Wite backpressure test completed");

    endtask

    task automatic simultaneous_read_write;

        @(negedge ACLK);
        ARADDR  = 32'h00;
        ARVALID = 1;
        RREADY  = 0;

        AWADDR  = 32'h04;
        AWVALID = 1;
        WDATA   = 32'hAABBCCDD;
        WSTRB   = 4'b1111;
        WVALID  = 1;

        do @(posedge ACLK);
        while (!(ARREADY && AWREADY && WREADY));

        @(negedge ACLK);
        ARVALID = 0;
        AWVALID = 0;
        WVALID  = 0;

        wait (RVALID == 1 && BVALID ==1);

        #1;

        if (RDATA == 32'h12345678 && RRESP == 2'b00)
            $display("PASS: Simultaneous read");
        else
            $display("FAIL: Simultaneous read");

        if (BRESP == 2'b00)
            $display("PASS: Simultaneous write");
        else
            $display("FAIL: Simultaneous write");

        @(negedge ACLK);
        RREADY = 1;
        BREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        RREADY = 0;
        BREADY = 0;

    endtask

    task automatic reset_during_write_test;

        @(negedge ACLK);

        AWADDR  = 32'h00;
        AWVALID = 1;

        WDATA   = 32'hDEADBEEF;
        WSTRB   = 4'b1111;
        WVALID  = 1;

        BREADY = 0;

        do @(posedge ACLK);
        while (!(AWREADY && WREADY));

        @(negedge ACLK);

        AWVALID = 0;
        WVALID  = 0;

        wait (BVALID == 1);

        $display("Write response generated");

        @(negedge ACLK);
        ARESETn = 0;

        repeat (2) @(posedge ACLK);

        #1;

        if (BVALID == 0 && RVALID == 0)
            $display("PASS: VALID outputs cleared by reset");
        else
            $display("FAIL: VALID outputs not cleared by reset");

        @(negedge ACLK);
        ARESETn = 1;

        BREADY = 0;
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
    
    write_register(32'h00, 32'h12345678, 4'b1111, 2'b00);

    $display("Testing RESET during WRITE");
    reset_during_write_test();
    read_register(32'h00, 32'h00000000, 2'b00);
    read_register(32'h08, 32'h00000001, 2'b00);

    $finish;
  end
  
endmodule