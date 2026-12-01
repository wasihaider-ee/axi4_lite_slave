//Register Bank Module

module register_bank(
	input 	logic 	clk,
  	input 	logic 	reset_n,
  	input 	logic 	write_enable,
  	input 	logic 	[31:0] 	write_addr,
  	input 	logic 	[31:0] 	write_data,
    input 	logic 	[3:0] 	write_strb,
    input 	logic 	[31:0] 	read_addr,
    output 	logic 	[31:0] 	read_data
);
  
  //Registers
  logic [31:0] control_reg;
  logic [31:0] config_reg;
  logic [31:0] status_reg;
  logic [31:0] data_reg;
  
  //WRITE operations
  always_ff @(posedge clk or negedge reset_n) begin
      if (!reset_n) begin
        control_reg		<= 32'h00000000;
        config_reg		<= 32'h00000000;
        status_reg		<= 32'h00000001;
        data_reg		<= 32'h00000000;
      end
  
      else if (write_enable) begin
          case (write_addr)
              32'h00000000: begin
                  for (int i = 0; i < 4; i++) begin
                      if (write_strb[i]) begin
                          control_reg[i*8 +: 8] <= write_data[i*8 +: 8];
                      end
                  end
              end
              32'h00000004: begin
                  for (int i = 0; i < 4; i++) begin
                      if (write_strb[i]) begin
                          config_reg[i*8 +: 8] <= write_data[i*8 +: 8];
                      end
                  end
              end
              32'h0000000C: begin
                  for (int i = 0; i < 4; i++) begin
                      if (write_strb[i]) begin
                          data_reg[i*8 +: 8] <= write_data[i*8 +: 8];
                      end
                  end
              end
              default: begin
                //Do nothing
              end
          endcase
      end
  end
  
  //READ operations
    always_comb begin
        case (read_addr)
        32'h00000000:	read_data = control_reg;
        32'h00000004:	read_data = config_reg;
        32'h00000008:	read_data = status_reg;
        32'h0000000C:	read_data = data_reg;
        default:		read_data = 32'h00000000;
        endcase
    end
endmodule

//AXI4-Lite Slave Module

module axi4_lite_slave(
	input logic ACLK,
  	input logic ARESETn,
  	
  	//READ channels
  	input logic 		ARVALID,
  	output logic 		ARREADY,
  	input logic [31:0] 	ARADDR,
  	output logic 		RVALID,
  	input logic 		RREADY,
  	output logic [31:0] RDATA,
  	output logic [1:0] 	RRESP,
  
  	//WRITE channels
  	input logic			AWVALID,
  	output logic		AWREADY,
  	input logic [31:0]	AWADDR,
  	input logic			WVALID,
  	output logic		WREADY,
  	input logic	[31:0]	WDATA,
  	input logic [3:0]	WSTRB,
  	output logic		BVALID,
  	input logic			BREADY,
 	output logic [1:0]	BRESP
);
  
  //READ FSM Declaration
  typedef enum logic [1:0]{
  	IDLE,
    READ,
    RESPONSE
  } read_state_t;
  
  read_state_t read_state;
  
  logic [31:0] 	read_addr_reg;
  logic [31:0]	read_data_reg;
  logic [1:0] 	read_resp_reg;
  logic [31:0]	bank_read_addr;
  logic [31:0]	bank_read_data;
  
  //READ channel outputs
  assign ARREADY 		= (read_state == IDLE);
  assign RVALID 		= (read_state == RESPONSE);
  assign RDATA 			= read_data_reg;
  assign RRESP			= read_resp_reg;
  assign bank_read_addr = read_addr_reg;
  
  //WRITE FSM Declaration
  typedef enum logic [1:0]{
  	W_IDLE,
    W_WRITE,
    W_RESPONSE
  } write_state_t;
  
  write_state_t write_state;
  
  logic [31:0] 	write_addr_reg;
  logic [31:0]	write_data_reg;
  logic [3:0] 	write_strb_reg;
  logic [1:0]	write_resp_reg;
  
  logic aw_done;
  logic w_done;
  logic bank_write_enable;
  
  //WRITE channel outputs
  assign AWREADY 			= (write_state == W_IDLE) && !aw_done;
  assign WREADY				= (write_state == W_IDLE) && !w_done;
  assign BVALID				= (write_state == W_RESPONSE);
  assign BRESP				= write_resp_reg;
  assign bank_write_enable 	= (write_state == W_WRITE);
  
  //Register bank connections
  register_bank u_register_bank(
    .clk (ACLK),
    .reset_n (ARESETn),
    .read_addr (bank_read_addr),
    .read_data (bank_read_data),
    .write_enable (bank_write_enable),
    .write_addr (write_addr_reg),
    .write_data (write_data_reg),
    .write_strb (write_strb_reg)
  );
  
  //READ FSM
  always_ff @(posedge ACLK or negedge ARESETn) begin
    if (!ARESETn) begin
      	read_state		<= IDLE;
    	read_addr_reg 	<= 32'h00000000;
      	read_data_reg 	<= 32'h00000000;
      	read_resp_reg 	<= 2'b00;
    end
    
    else begin
      	case (read_state)
          IDLE: begin
            if (ARREADY && ARVALID) begin
              read_addr_reg <= ARADDR;
              
              read_state	<= READ;
            end
          end
          
          READ: begin
            case (read_addr_reg)
              32'h00000000: begin
                read_data_reg <= bank_read_data;
                read_resp_reg <= 2'b00;
              end
              32'h00000004: begin
                read_data_reg <= bank_read_data;
                read_resp_reg <= 2'b00;
              end
              32'h00000008: begin
                read_data_reg <= bank_read_data;
                read_resp_reg <= 2'b00;
              end
              32'h0000000C: begin
                read_data_reg <= bank_read_data;
                read_resp_reg <= 2'b00;
              end
              
              default: begin
                read_data_reg <= 32'h00000000;
                read_resp_reg <= 2'b11;
              end
              
            endcase
            
            read_state <= RESPONSE;
          end
          
          RESPONSE: begin
            if (RVALID && RREADY) begin
              read_state <= IDLE;
            end
          end
        endcase
    end
  end
  
  //WRITE FSM
  always_ff @(posedge ACLK or negedge ARESETn) begin
    if (!ARESETn) begin
      write_state 			<= W_IDLE;
      write_addr_reg 		<= 32'h00000000;
      write_data_reg		<= 32'h00000000;
      write_strb_reg		<= 4'b0000;
      write_resp_reg		<= 2'b00;
      aw_done				<= 1'b0;
      w_done				<= 1'b0;
    end
    
    else begin
      case (write_state)
        
        W_IDLE: begin
          if (AWREADY && AWVALID) begin
            write_addr_reg 	<= AWADDR;
            aw_done			<= 1'b1;
          end
          if (WREADY && WVALID) begin
            write_data_reg	<= WDATA;
            write_strb_reg	<= WSTRB;
            w_done			<= 1'b1;
          end
          if ((aw_done || (AWREADY && AWVALID)) && (w_done || (WREADY && WVALID))) 
            begin
            write_state 		<= W_WRITE;
          end
        end
        
        W_WRITE: begin
          case (write_addr_reg)
            32'h00000000: begin
              write_resp_reg <= 2'b00;
            end
            32'h00000004: begin
              write_resp_reg <= 2'b00;
            end
            32'h00000008: begin
              write_resp_reg <= 2'b10;
            end
            32'h0000000C: begin
              write_resp_reg <= 2'b00;
            end
            default: begin 
              write_resp_reg <= 2'b11;
            end
          endcase
          
          write_state <= W_RESPONSE; 
        end
        
        W_RESPONSE: begin
          if (BREADY && BVALID) begin
            write_state <= W_IDLE;
            aw_done		<= 1'b0;
            w_done		<= 1'b0;
          end
        end
        
      endcase
    end
    
  end
  
endmodule