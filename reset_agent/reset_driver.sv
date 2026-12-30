class reset_driver extends uvm_driver #(reset_trans);

    	`uvm_component_utils(reset_driver)

    	reset_agent_config reset_cfg;

    	virtual reset_interface.RST_DRV_MP reset_vif;

    	function new(string name = "reset_driver", uvm_component parent = null);
        	super.new(name, parent);
    	endfunction

    	function void build_phase(uvm_phase phase);

        	super.build_phase(phase);

        	if (!uvm_config_db #(reset_agent_config)::get( this, "", "reset_agent_config", reset_cfg))
            		`uvm_fatal("RESET_DRIVER", "Unable to get reset_agent_config")

    	endfunction

    	function void connect_phase(uvm_phase phase);

        	super.connect_phase(phase);
        	reset_vif = reset_cfg.reset_vif;

    	endfunction

	task run_phase(uvm_phase phase);

    		super.run_phase(phase);

    		forever 
		begin

        		seq_item_port.get_next_item(req);

        		reset_vif.rst_drv_cb.reset <= req.reset;

        		`uvm_info("RESET_DRIVER", $sformatf("Reset value driven = %0b", req.reset), UVM_MEDIUM)

        		repeat(5)@(reset_vif.rst_drv_cb);

        		seq_item_port.item_done();

    		end

	endtask
endclass
