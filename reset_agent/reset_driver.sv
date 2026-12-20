class reset_driver extends uvm_driver #(axi_xtn);

    	`uvm_component_utils(reset_driver)

    	reset_agent_config reset_cfg;

    	virtual reset_if.RESET_DRV_MP reset_vif;

    	axi_xtn xtn;

    	extern function new(string name = "reset_driver", uvm_component parent = null);
    	extern function void build_phase(uvm_phase phase);
    	extern function void connect_phase(uvm_phase phase);
    	extern task run_phase(uvm_phase phase);
    	extern task drive_reset(axi_xtn xtn);

endclass


function reset_driver::new(string name = "reset_driver", uvm_component parent = null);
	 super.new(name, parent);
endfunction


function void reset_driver::build_phase(uvm_phase phase);

    	super.build_phase(phase);

    	if (!uvm_config_db #(reset_agent_config)::get( this, "", "reset_agent_config", reset_cfg))
        	`uvm_fatal("RESET_DRIVER", "Unable to get reset_agent_config")

endfunction


function void reset_driver::connect_phase(uvm_phase phase);

    	super.connect_phase(phase);
    	reset_vif = reset_cfg.reset_vif;

endfunction


task reset_driver::run_phase(uvm_phase phase);

    	reset_vif.reset_drv_cb.ARESETn <= 1'b1;

    	forever 
	begin

        	seq_item_port.get_next_item(xtn);

        	drive_reset(xtn);

        	seq_item_port.item_done();

    	end

endtask


task reset_driver::drive_reset(axi_xtn xtn);

    	if (xtn.reset == 1'b0) 
	begin
		`uvm_info("RESET_DRIVER", "Reset asserted", UVM_MEDIUM)

        	reset_vif.reset_drv_cb.ARESETn <= 1'b0;

        	repeat (5)
            		@(reset_vif.reset_drv_cb);

        	reset_vif.reset_drv_cb.ARESETn <= 1'b1;

        	@(reset_vif.reset_drv_cb);

        	`uvm_info("RESET_DRIVER", "Reset deasserted", UVM_MEDIUM)

    	end

endtask
