class reset_monitor extends uvm_monitor;

    	`uvm_component_utils(reset_monitor)

    	reset_agent_config reset_cfg;

    	virtual reset_if.RESET_MON_MP reset_vif;

    	bit previous_reset;

    	extern function new(string name = "reset_monitor", uvm_component parent = null);
    	extern function void build_phase(uvm_phase phase);
    	extern function void connect_phase(uvm_phase phase);
    	extern task run_phase(uvm_phase phase);

endclass



function reset_monitor::new(string name = "reset_monitor", uvm_component parent = null);
    	super.new(name, parent);
endfunction



function void reset_monitor::build_phase(uvm_phase phase);

    	super.build_phase(phase);

    	if (!uvm_config_db #(reset_agent_config)::get( this, "", "reset_agent_config", reset_cfg))
		`uvm_fatal("RESET_MONITOR", "Unable to get reset_agent_config")
endfunction



function void reset_monitor::connect_phase(uvm_phase phase);

    	super.connect_phase(phase);
    	reset_vif = reset_cfg.reset_vif;

endfunction



task reset_monitor::run_phase(uvm_phase phase);

    	previous_reset = reset_vif.ARESETn;

    	forever 
	begin

        	@(reset_vif.ARESETn);

        	if (reset_vif.ARESETn === 1'b0 && previous_reset === 1'b1) 
		begin
			`uvm_info("RESET_MONITOR", "RESET ASSERTED", UVM_MEDIUM)
        	end

        	else if (reset_vif.ARESETn === 1'b1 && previous_reset === 1'b0) 
		begin
			`uvm_info("RESET_MONITOR", "RESET DEASSERTED", UVM_MEDIUM)
        	end

        	previous_reset = reset_vif.ARESETn;

    	end

endtask
