module tb;

	reg clk;
	reg rst;
	integer r;
	wire x3  = tb.soc_inst.inst_my_pipeline_project.inst_regs.regs[3];
	wire x26 = tb.soc_inst.inst_my_pipeline_project.inst_regs.regs[26];
	wire x27 = tb.soc_inst.inst_my_pipeline_project.inst_regs.regs[27];
	
	always #10 clk = ~clk;
	
	initial begin
		clk <= 1'b1;
		rst <= 1'b0;
		#30;
		rst <= 1'b1;	
	end
	
	//rom 初始�???????
	 initial begin
	 	$readmemh("D:/cpu_risc_v/generated/rv32ui-p-lw.txt",tb.soc_inst.inst_inst_mem.inst_mem);
//	 	 读入数据

	 end
	 initial begin
		$readmemh("D:/cpu_risc_v/generated/rv32ui-p-lw.txt",tb.soc_inst.inst_data_mem.data_mem); 
	 end

	initial begin
	// 	while(1)begin
	// 		@(posedge clk) 
	// 		$display("x27 register value is %d",tb.soc_inst.inst_my_pipeline_project.inst_regs.regs[27]);
	// 		$display("x28 register value is %d",tb.soc_inst.inst_my_pipeline_project.inst_regs.regs[28]);
	// 		$display("x29 register value is %d",tb.soc_inst.inst_my_pipeline_project.inst_regs.regs[29]);
	// 		$display("---------------------------");
	// 		$display("---------------------------");
	// 	end
	// end
	wait(x26 == 32'b1);
		
		#200;
		if(x27 == 32'b1) begin
			$display("############################");
			$display("########  pass  !!!#########");
			$display("############################");
		end
		else begin
			$display("############################");
			$display("########  fail  !!!#########");
			$display("############################");
			$display("fail testnum = %2d", x3);
			for(r = 0;r < 31; r = r + 1)begin
				$display("x%2d register value is %d",r,tb.soc_inst.inst_my_pipeline_project.inst_regs.regs[r]);	
			end	
		end
	end
	soc soc_inst(
		.clk   		(clk),
		.rst 		(rst)
	);


	
endmodule