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
endmodule