class master_driver extends uvm_driver #(axi_xtn);

    	`uvm_component_utils(master_driver)

    	master_agent_config mas_cfg;

    	virtual axi_master_interface.MAST_DRV_MP mas_if;

    	axi_xtn xtn;

    	semaphore sem;
    	semaphore sem1;
    	semaphore sem2;
    	semaphore sem3;
    	semaphore sem4;
    	semaphore sem5;
    	semaphore sem6;
    	semaphore sem7;

    	extern function new(string name = "master_driver", uvm_component parent = null);
    	extern function void build_phase(uvm_phase phase);
    	extern function void connect_phase(uvm_phase phase);
    	extern task run_phase(uvm_phase phase);
    	extern task drive(axi_xtn xtn);
    	extern task drive_write_address(axi_xtn xtn);
    	extern task drive_write_data(axi_xtn xtn);
    	extern task drive_write_response(axi_xtn xtn);
    	extern task drive_read_address(axi_xtn xtn);
    	extern task drive_read_data(axi_xtn xtn);

endclass

function master_driver::new(string name = "master_driver", uvm_component parent = null);

    	super.new(name, parent);
    	sem  = new();
    	sem1 = new();
    	sem2 = new(1);
    	sem3 = new(1);
    	sem4 = new(1);
    	sem5 = new(1);
    	sem6 = new(1);
    	sem7 = new();

endfunction

function void master_driver::build_phase(uvm_phase phase);

    	super.build_phase(phase);

    	if (!uvm_config_db #(master_agent_config)::get( this, "", "master_agent_config", mas_cfg))
        	`uvm_fatal("CONFIG", "Unable to get master_agent_config")

endfunction


function void master_driver::connect_phase(uvm_phase phase);

    	super.connect_phase(phase);

    	mas_if = mas_cfg.mas_if;

endfunction

task master_driver::run_phase(uvm_phase phase);

    forever begin

        seq_item_port.get_next_item(xtn);

        drive(xtn);

        seq_item_port.item_done();

    end

endtask

task master_driver::drive(axi_xtn xtn);

    	fork
        	begin
            		sem2.get(1);
                	drive_write_address(xtn);
			sem2.put(1);
			sem.put(1);
        	end

        	begin
			sem.get(1);
			sem3.get(1);
                	drive_write_data(xtn);
			sem3.put(1);
			sem1.put(1);
        	end

        	begin
            		sem1.get(1);
			sem4.get(1);
                	drive_write_response(xtn);
			sem4.put(1);
        	end

        	begin
            		sem5.get(1);
                	drive_read_address(xtn);
			sem5.put(1);
			sem7.put(1);
        	end

        	begin
            		sem7.get(1);
			sem6.get(1);
                	drive_read_data(xtn);
			sem6.put(1);
        	end
	join_any

endtask

task master_driver::drive_write_address(axi_xtn xtn);

    	@(mas_if.mast_drv_cb);

    	mas_if.mast_drv_cb.AWVALID <= 1'b1;
    	mas_if.mast_drv_cb.AWID    <= xtn.AWID;
    	mas_if.mast_drv_cb.AWADDR  <= xtn.AWADDR;
    	mas_if.mast_drv_cb.AWLEN   <= xtn.AWLEN;
    	mas_if.mast_drv_cb.AWSIZE  <= xtn.AWSIZE;
    	mas_if.mast_drv_cb.AWBURST <= xtn.AWBURST;
    	mas_if.mast_drv_cb.AWLOCK  <= xtn.AWLOCK;
    	mas_if.mast_drv_cb.AWCACHE <= xtn.AWCACHE;
    	mas_if.mast_drv_cb.AWPROT  <= xtn.AWPROT;
    	mas_if.mast_drv_cb.AWQOS   <= xtn.AWQOS;
    	mas_if.mast_drv_cb.AWUSER  <= xtn.AWUSER;

    	do begin
        	@(mas_if.mast_drv_cb);
    	end
    	while (!mas_if.mast_drv_cb.AWREADY);

    	mas_if.mast_drv_cb.AWVALID <= 1'b0;

    	`uvm_info("AXI_MASTER_DRIVER_WRITE_ADDRESS", $sformatf("Write address transaction:\n%s", xtn.sprint()), UVM_LOW)

endtask


task master_driver::drive_write_data(axi_xtn xtn);

    	for (int i = 0; i < xtn.AWLEN + 1; i++) 
	begin

        	@(mas_if.mast_drv_cb);

        	mas_if.mast_drv_cb.WVALID <= 1'b1;
        	mas_if.mast_drv_cb.WUSER  <= xtn.WUSER;
        	mas_if.mast_drv_cb.WDATA  <= xtn.WDATA[i];
        	mas_if.mast_drv_cb.WSTRB  <= xtn.WSTRB[i];

        	if (i == xtn.AWLEN)
            		mas_if.mast_drv_cb.WLAST <= 1'b1;
        	else
            		mas_if.mast_drv_cb.WLAST <= 1'b0;

        	do begin
            		@(mas_if.mast_drv_cb);
        	end
        	while (!mas_if.mast_drv_cb.WREADY);

    	end

    	mas_if.mast_drv_cb.WVALID <= 1'b0;
    	mas_if.mast_drv_cb.WLAST  <= 1'b0;

    	`uvm_info("AXI_MASTER_DRIVER_WRITE_DATA", $sformatf("Write data transaction:\n%s", xtn.sprint()), UVM_LOW)

endtask

task master_driver::drive_write_response(axi_xtn xtn);

    	mas_if.mast_drv_cb.BREADY <= 1'b1;

    	@(mas_if.mast_drv_cb);

    	do begin
        	@(mas_if.mast_drv_cb);
    	end
    	while (!mas_if.mast_drv_cb.BVALID);

    	mas_if.mast_drv_cb.BREADY <= 1'b0;

    	`uvm_info("AXI_MASTER_DRIVER_WRITE_RESPONSE", "Write response received", UVM_LOW)

endtask



task master_driver::drive_read_address(axi_xtn xtn);

    	@(mas_if.mast_drv_cb);

    	mas_if.mast_drv_cb.ARVALID <= 1'b1;
    	mas_if.mast_drv_cb.ARID    <= xtn.ARID;
    	mas_if.mast_drv_cb.ARADDR  <= xtn.ARADDR;
   	mas_if.mast_drv_cb.ARLEN   <= xtn.ARLEN;
    	mas_if.mast_drv_cb.ARSIZE  <= xtn.ARSIZE;
    	mas_if.mast_drv_cb.ARBURST <= xtn.ARBURST;
    	mas_if.mast_drv_cb.ARLOCK  <= xtn.ARLOCK;
    	mas_if.mast_drv_cb.ARCACHE <= xtn.ARCACHE;
    	mas_if.mast_drv_cb.ARPROT  <= xtn.ARPROT;
    	mas_if.mast_drv_cb.ARQOS   <= xtn.ARQOS;
    	mas_if.mast_drv_cb.ARUSER  <= xtn.ARUSER;

    	do begin
        	@(mas_if.mast_drv_cb);
    	end
    	while (!mas_if.mast_drv_cb.ARREADY);

    	mas_if.mast_drv_cb.ARVALID <= 1'b0;

    	`uvm_info("AXI_MASTER_DRIVER_READ_ADDRESS", $sformatf("Read address transaction:\n%s", xtn.sprint()), UVM_LOW)

endtask

task master_driver::drive_read_data(axi_xtn xtn);

    	xtn.RDATA = new[xtn.ARLEN + 1];

    	for (int i = 0; i < xtn.ARLEN + 1; i++) 
	begin
        	mas_if.mast_drv_cb.RREADY <= 1'b1;

        	do begin
            		@(mas_if.mast_drv_cb);
        	end
        	while (!mas_if.mast_drv_cb.RVALID);

        	xtn.RDATA[i] = mas_if.mast_drv_cb.RDATA;

    	end

    	mas_if.mast_drv_cb.RREADY <= 1'b0;

    	`uvm_info("AXI_MASTER_DRIVER_READ_DATA", $sformatf("Read data transaction:\n%s", xtn.sprint()), UVM_LOW)

endtask
