class reset_agent_config extends uvm_object;

    	`uvm_object_utils(reset_agent_config)

    	virtual reset_if.RESET_DRV_MP reset_vif;

    	uvm_active_passive_enum is_active = UVM_ACTIVE;

    	function new(string name = "reset_agent_config");
        	super.new(name);
    	endfunction

endclass
