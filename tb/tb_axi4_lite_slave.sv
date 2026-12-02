module tb_axi4_lite_slave;
  
  integer total_checks = 0;
  integer errors = 0;
  
  logic ACLK;
  logic ARESETn;
  logic [31:0] expected_regs [0:3];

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
        
        total_checks = total_checks + 1;

        if (RDATA == expected_data && RRESP == expected_resp) begin
            $display("PASS: Address %h, Data %h, RRESP %b", address, RDATA, RRESP);
        end
        else begin
            errors = errors + 1;
            $display("FAIL: Address %h, Expected %h, RESP %b, Received %h, RESP %b", address, expected_data, expected_resp, RDATA, RRESP);
        end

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
        
        total_checks = total_checks + 1;

        if (BRESP == expected_resp) begin
            $display("PASS: Address %h, Data %h, BRESP %b", address, write_data, BRESP);
        end
        else begin
            errors = errors + 1;
            $display("FAIL: Address %h, Expected BRESP %b, Received BRESP %b", address, expected_resp, BRESP);
        end

        if (BRESP === 2'b00 && expected_resp === 2'b00)
            update_reference_model(address, write_data, write_strb);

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

        // Send address first
        @(negedge ACLK);
        AWADDR = address;
        AWVALID = 1;

        do @(posedge ACLK);
        while (!AWREADY);

        @(negedge ACLK);
        AWVALID = 0;

        // Send data two cycles later
        repeat (2) @(negedge ACLK);

        WDATA = write_data;
        WSTRB = 4'b1111;
        WVALID = 1;

        do @(posedge ACLK);
        while (!WREADY);

        @(negedge ACLK);
        WVALID = 0;

        // Check response
        wait (BVALID == 1);
        #1;

        total_checks = total_checks + 1;

        if (BRESP === 2'b00) begin
            $display("PASS: AW-first write, Address %h", address);
            update_reference_model(address, write_data, 4'b1111);
        end
        else begin
            errors = errors + 1;
            $display("FAIL: AW-first write, BRESP %b", BRESP);
        end

        // Accept response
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

        // Send data first
        @(negedge ACLK);
        WDATA = write_data;
        WSTRB = 4'b1111;
        WVALID = 1;

        do @(posedge ACLK);
        while (!WREADY);

        @(negedge ACLK);
        WVALID = 0;

        // Send address two cycles later
        repeat (2) @(negedge ACLK);

        AWADDR = address;
        AWVALID = 1;

        do @(posedge ACLK);
        while (!AWREADY);

        @(negedge ACLK);
        AWVALID = 0;

        // Check response
        wait (BVALID == 1);
        #1;

        total_checks = total_checks + 1;

        if (BRESP === 2'b00) begin
            $display("PASS: W-first write, Address %h", address);
            update_reference_model(address, write_data, 4'b1111);
        end
        else begin
            errors = errors + 1;
            $display("FAIL: W-first write, BRESP %b", BRESP);
        end

        // Accept response
        @(negedge ACLK);
        BREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        BREADY = 0;

    endtask

    task automatic write_backpressure_test;

        logic [1:0] saved_bresp;
        integer i;

        // Send write address and data
        @(negedge ACLK);

        AWADDR = 32'h00;
        AWVALID = 1;

        WDATA = 32'hABCDEF12;
        WSTRB = 4'b1111;
        WVALID = 1;

        BREADY = 0;

        do @(posedge ACLK);
        while (!(AWREADY && WREADY));

        @(negedge ACLK);
        AWVALID = 0;
        WVALID = 0;

        // Wait for write response
        wait (BVALID == 1);
        #1;

        saved_bresp = BRESP;

        // Hold BREADY LOW for three cycles
        repeat (3) begin

            @(posedge ACLK);
            #1;

            total_checks = total_checks + 1;

            if (BVALID === 1'b1 && BRESP === saved_bresp) begin
                $display("PASS: Write response stable during backpressure");
            end
            else begin
                errors = errors + 1;
                $display("FAIL: Write response changed during backpressure");
            end

        end

        // Now accept the response
        @(negedge ACLK);
        BREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        BREADY = 0;

        // Update reference model
        update_reference_model(
            32'h00,
            32'hABCDEF12,
            4'b1111
        );

    endtask
    
    task automatic simultaneous_read_write;

        // Start read and write at the same time
        @(negedge ACLK);

        ARADDR = 32'h00;
        ARVALID = 1;
        RREADY = 0;

        AWADDR = 32'h04;
        AWVALID = 1;

        WDATA = 32'hAABBCCDD;
        WSTRB = 4'b1111;
        WVALID = 1;
        BREADY = 0;

        // Wait until all three address/data handshakes occur
        do @(posedge ACLK);
        while (!(ARREADY && AWREADY && WREADY));

        @(negedge ACLK);
        ARVALID = 0;
        AWVALID = 0;
        WVALID = 0;

        // Wait for both responses
        wait (RVALID == 1 && BVALID == 1);
        #1;

        // Check read response
        total_checks = total_checks + 1;

        if (RDATA === expected_regs[0] &&
            RRESP === 2'b00) begin
            $display("PASS: Simultaneous read response");
        end
        else begin
            errors = errors + 1;
            $display("FAIL: Simultaneous read response. Expected %h, got %h",
                    expected_regs[0], RDATA);
        end

        // Check write response
        total_checks = total_checks + 1;

        if (BRESP === 2'b00) begin
            $display("PASS: Simultaneous write response");

            update_reference_model(
                32'h04,
                32'hAABBCCDD,
                4'b1111
            );
        end
        else begin
            errors = errors + 1;
            $display("FAIL: Simultaneous write response. BRESP=%b", BRESP);
        end

        // Accept both responses
        @(negedge ACLK);
        RREADY = 1;
        BREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        RREADY = 0;
        BREADY = 0;

    endtask
    
    task automatic reset_during_write_test;

        // Start a write transaction
        @(negedge ACLK);

        AWADDR = 32'h00;
        AWVALID = 1;

        WDATA = 32'hDEADBEEF;
        WSTRB = 4'b1111;
        WVALID = 1;

        BREADY = 0;

        do @(posedge ACLK);
        while (!(AWREADY && WREADY));

        @(negedge ACLK);
        AWVALID = 0;
        WVALID = 0;

        // Wait until the write response is pending
        wait (BVALID == 1);

        // Assert reset while response is pending
        @(negedge ACLK);
        ARESETn = 0;

        // Allow asynchronous reset to take effect
        #1;

        total_checks = total_checks + 1;

        if (BVALID === 1'b0 && RVALID === 1'b0) begin
            $display("PASS: VALID signals cleared during reset");
        end
        else begin
            errors = errors + 1;
            $display("FAIL: VALID signals not cleared during reset");
        end

        // Release reset
        repeat (2) @(negedge ACLK);
        ARESETn = 1;

        // Restore reference model to reset values
        expected_regs[0] = 32'h00000000;
        expected_regs[1] = 32'h00000000;
        expected_regs[2] = 32'h00000001;
        expected_regs[3] = 32'h00000000;

        BREADY = 0;
        RREADY = 0;

    endtask

    task automatic update_reference_model(
        input [31:0] address,
        input [31:0] write_data,
        input [3:0] write_strb
    );

        integer i;

        case (address)

            32'h00: begin
                for (i = 0; i < 4; i = i + 1)
                    if (write_strb[i])
                        expected_regs[0][i*8 +: 8] =
                            write_data[i*8 +: 8];
            end

            32'h04: begin
                for (i = 0; i < 4; i = i + 1)
                    if (write_strb[i])
                        expected_regs[1][i*8 +: 8] =
                            write_data[i*8 +: 8];
            end

            32'h0C: begin
                for (i = 0; i < 4; i = i + 1)
                    if (write_strb[i])
                        expected_regs[3][i*8 +: 8] =
                            write_data[i*8 +: 8];
            end

        endcase

    endtask

    task automatic randomized_test;

        integer i;
        integer reg_index;
        logic [31:0] random_address;
        logic [31:0] random_data;
        logic [3:0] random_strb;

        $display("Starting Randomized Testing");

        for (i = 0; i < 200; i = i + 1) begin

            reg_index = $urandom_range(0, 2);

            case (reg_index)
                0: random_address = 32'h00;
                1: random_address = 32'h04;
                2: random_address = 32'h0C;
            endcase

            random_data = $urandom;
            random_strb = $urandom_range(0, 15);

            write_register(
                random_address,
                random_data,
                random_strb,
                2'b00
            );

            case (reg_index)
                0: check_register(random_address, 0);
                1: check_register(random_address, 1);
                2: check_register(random_address, 3);
            endcase

        end

        $display("Randomized testing completed: 200 transactions");

    endtask

    task automatic check_register(
        input [31:0] address,
        input integer reg_index
    );

        read_register(
            address,
            expected_regs[reg_index],
            2'b00
        );

    endtask

    task automatic read_backpressure_test(
        input [31:0] address,
        input [31:0] expected_data
    );

        logic [31:0] saved_rdata;
        logic [1:0] saved_rresp;
        integer i;

        // Send read address
        @(negedge ACLK);
        ARADDR = address;
        ARVALID = 1;
        RREADY = 0;

        do @(posedge ACLK);
        while (!ARREADY);

        @(negedge ACLK);
        ARVALID = 0;

        // Wait for read response
        wait (RVALID == 1);
        #1;

        saved_rdata = RDATA;
        saved_rresp = RRESP;

        // Check initial response
        total_checks = total_checks + 1;

        if (RDATA === expected_data && RRESP === 2'b00) begin
            $display("PASS: Read response data and response code");
        end
        else begin
            errors = errors + 1;
            $display("FAIL: Read response. Expected %h, got %h",
                    expected_data, RDATA);
        end

        // Hold RREADY LOW for three cycles
        repeat (3) begin

            @(posedge ACLK);
            #1;

            total_checks = total_checks + 1;

            if (RVALID === 1'b1 &&
                RDATA === saved_rdata &&
                RRESP === saved_rresp) begin

                $display("PASS: Read response stable during backpressure");
            end
            else begin
                errors = errors + 1;
                $display("FAIL: Read response changed during backpressure");
            end

        end

        // Accept the response
        @(negedge ACLK);
        RREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        RREADY = 0;

    endtask

    task automatic read_address_blocking_test;

        // Start first read transaction
        @(negedge ACLK);
        ARADDR = 32'h00;
        ARVALID = 1;
        RREADY = 0;

        do @(posedge ACLK);
        while (!ARREADY);

        @(negedge ACLK);
        ARVALID = 0;

        // Wait for response
        wait (RVALID == 1);

        // Attempt another read while first response is pending
        @(negedge ACLK);
        ARADDR = 32'h04;
        ARVALID = 1;

        // Check that the slave does not accept another address
        @(posedge ACLK);
        #1;

        total_checks = total_checks + 1;

        if (ARREADY === 1'b0) begin
            $display("PASS: ARREADY LOW while read response is pending");
        end
        else begin
            errors = errors + 1;
            $display("FAIL: ARREADY HIGH while read response is pending");
        end

        // Accept first response
        @(negedge ACLK);
        ARVALID = 0;
        RREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        RREADY = 0;

        // Check that the slave can accept a new read after response completion
        total_checks = total_checks + 1;

        if (ARREADY === 1'b1) begin
            $display("PASS: ARREADY restored after response completion");
        end
        else begin
            errors = errors + 1;
            $display("FAIL: ARREADY not restored after response completion");
        end

    endtask

    task automatic write_channel_blocking_test;

        // Start first write transaction
        @(negedge ACLK);
        AWADDR = 32'h00;
        AWVALID = 1;

        WDATA = 32'h12345678;
        WSTRB = 4'b1111;
        WVALID = 1;

        BREADY = 0;

        do @(posedge ACLK);
        while (!(AWREADY && WREADY));

        @(negedge ACLK);
        AWVALID = 0;
        WVALID = 0;

        // Wait for write response
        wait (BVALID == 1);

        // Attempt another write while response is pending
        @(negedge ACLK);
        AWADDR = 32'h04;
        AWVALID = 1;

        WDATA = 32'hAABBCCDD;
        WSTRB = 4'b1111;
        WVALID = 1;

        @(posedge ACLK);
        #1;

        // Check that new write channels are blocked
        total_checks = total_checks + 1;

        if (AWREADY === 1'b0 && WREADY === 1'b0) begin
            $display("PASS: AWREADY and WREADY LOW during pending response");
        end
        else begin
            errors = errors + 1;
            $display("FAIL: Write channels accepted a transaction during pending response");
        end

        // Accept the first response
        @(negedge ACLK);
        AWVALID = 0;
        WVALID = 0;
        BREADY = 1;

        @(posedge ACLK);

        @(negedge ACLK);
        BREADY = 0;

        // Update reference model after successful first write
        update_reference_model(
            32'h00,
            32'h12345678,
            4'b1111
        );

        // Check that write channels are available again
        total_checks = total_checks + 1;

        if (AWREADY === 1'b1 && WREADY === 1'b1) begin
            $display("PASS: Write channels restored after response completion");
        end
        else begin
            errors = errors + 1;
            $display("FAIL: Write channels not restored after response completion");
        end

    endtask

    task automatic back_to_back_test;

        $display("\nStarting Back-to-Back Testing");

        // Transaction 1: CONTROL
        write_register(
            32'h00,
            32'h11111111,
            4'b1111,
            2'b00
        );

        // Transaction 2: CONFIG
        write_register(
            32'h04,
            32'h22222222,
            4'b1111,
            2'b00
        );

        // Transaction 3: DATA
        write_register(
            32'h0C,
            32'h33333333,
            4'b1111,
            2'b00
        );

        // Verify all three registers
        check_register(32'h00, 0);
        check_register(32'h04, 1);
        check_register(32'h0C, 3);

        $display("Back-to-back testing completed");

    endtask

    task automatic error_handling_test;

        $display("Starting Error Handling Tests");

        // 1. Attempt to write to read-only STATUS
        write_register(
            32'h08,
            32'hFFFFFFFF,
            4'b1111,
            2'b10
        );

        // STATUS must remain at its reset value
        read_register(
            32'h08,
            32'h00000001,
            2'b00
        );

        // 2. Attempt to write to an unmapped address
        write_register(
            32'h10,
            32'h12345678,
            4'b1111,
            2'b11
        );

        // 3. Read from an unmapped address
        read_register(
            32'h10,
            32'h00000000,
            2'b11
        );

        // 4. Attempt to write to an unaligned address
        write_register(
            32'h01,
            32'h12345678,
            4'b1111,
            2'b11
        );

        // 5. Attempt to read from an unaligned address
        read_register(
            32'h01,
            32'h00000000,
            2'b11
        );

        $display("Error Handling Tests Completed");

    endtask

    task automatic wstrb_test;

        $display("Starting WSTRB Tests");

        // Initialize CONTROL
        write_register(
            32'h00,
            32'h00000000,
            4'b1111,
            2'b00
        );

        // Individual byte writes
        write_register(32'h00, 32'hFFFFFFFF, 4'b0001, 2'b00);
        check_register(32'h00, 0);

        write_register(32'h00, 32'hFFFFFFFF, 4'b0010, 2'b00);
        check_register(32'h00, 0);

        write_register(32'h00, 32'hFFFFFFFF, 4'b0100, 2'b00);
        check_register(32'h00, 0);

        write_register(32'h00, 32'hFFFFFFFF, 4'b1000, 2'b00);
        check_register(32'h00, 0);

        // Multiple byte writes
        write_register(32'h00, 32'h12345678, 4'b0101, 2'b00);
        check_register(32'h00, 0);

        write_register(32'h00, 32'hAABBCCDD, 4'b1010, 2'b00);
        check_register(32'h00, 0);

        $display("WSTRB Tests Completed");

    endtask

    task automatic reset_during_read_test;

        // Start a read transaction
        @(negedge ACLK);
        ARADDR = 32'h00;
        ARVALID = 1;
        RREADY = 0;

        do @(posedge ACLK);
        while (!ARREADY);

        @(negedge ACLK);
        ARVALID = 0;

        // Wait until the read response is pending
        wait (RVALID == 1);

        // Confirm that a response was actually generated
        total_checks = total_checks + 1;

        if (RVALID === 1'b1) begin
            $display("PASS: Read response is pending before reset");
        end
        else begin
            errors = errors + 1;
            $display("FAIL: Read response was not pending before reset");
        end

        // Assert reset while RREADY is LOW
        @(negedge ACLK);
        ARESETn = 0;

        // Allow asynchronous reset to take effect
        #1;

        total_checks = total_checks + 1;

        if (RVALID === 1'b0) begin
            $display("PASS: RVALID cleared during reset");
        end
        else begin
            errors = errors + 1;
            $display("FAIL: RVALID not cleared during reset");
        end

        // Release reset
        repeat (2) @(negedge ACLK);
        ARESETn = 1;

        // Restore reference model to reset values
        expected_regs[0] = 32'h00000000;
        expected_regs[1] = 32'h00000000;
        expected_regs[2] = 32'h00000001;
        expected_regs[3] = 32'h00000000;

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
    
    expected_regs[0] = 32'h00000000;
    expected_regs[1] = 32'h00000000;
    expected_regs[2] = 32'h00000001;
    expected_regs[3] = 32'h00000000;

    write_register(32'h00, 32'h12345678, 4'b1111, 2'b00);
    check_register(32'h00, 0);

    // AW-before-W test
    write_aw_first(32'h04, 32'hAABBCCDD);
    check_register(32'h04, 1);

    // W-before-AW test
    write_w_first(32'h0C, 32'h11223344);
    check_register(32'h0C, 3);

    // Write response backpressure
    write_backpressure_test();
    check_register(32'h00, 0);

    // Read response backpressure
    read_backpressure_test(32'h00, expected_regs[0]);

    read_address_blocking_test();

    write_channel_blocking_test();

    // Simultaneous read and write
    simultaneous_read_write();

    // Verify that CONFIG was updated
    check_register(32'h04, 1);

    reset_during_write_test();
    reset_during_read_test();

    // Verify register reset values
    check_register(32'h00, 0);
    check_register(32'h04, 1);
    check_register(32'h08, 2);
    check_register(32'h0C, 3);

    // Back-to-back transactions
    back_to_back_test();

    // WSTRB byte-enable tests
    wstrb_test();

    // Error handling tests
    error_handling_test();

    // Back-to-back transactions
    back_to_back_test();

    // Randomized testing
    randomized_test();

    $display("\n================================");
    $display("       SIMULATION SUMMARY");
    $display("================================");
    $display("Total checks : %0d", total_checks);
    $display("Errors found : %0d", errors);

    if (errors == 0)
        $display("RESULT: ALL TESTS PASSED");
    else
        $display("RESULT: TESTS FAILED");

    $display("================================");

    $finish;
  end
  
endmodule