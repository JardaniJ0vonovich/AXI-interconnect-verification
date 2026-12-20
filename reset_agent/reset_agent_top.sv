class reset_agent_top extends uvm_env;

    	`uvm_component_utils(reset_agent_top)

    	reset_agent_config reset_cfg;

    	reset_agent reset_agt;

    	extern function new(string name = "reset_agent_top", uvm_component parent = null);
	extern function void build_phase(uvm_phase phase);

endclass


function reset_agent_top::new(string name = "reset_agent_top", uvm_component parent = null);
    	super.new(name, parent);
endfunction


function void reset_agent_top::build_phase(uvm_phase phase);

    	super.build_phase(phase);

    	if (!uvm_config_db #(reset_agent_config)::get( this, "", "reset_agent_config", reset_cfg))
        	`uvm_fatal("RESET_AGENT_TOP", "Unable to get reset_agent_config")

    	uvm_config_db #(reset_agent_config)::set( this, "reset_agt", "reset_agent_config", reset_cfg);

    	reset_agt = reset_agent::type_id::create( "reset_agt", this);

endfunction
