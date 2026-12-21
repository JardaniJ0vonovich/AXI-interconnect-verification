class reset_agent extends uvm_agent;

    	`uvm_component_utils(reset_agent)

    	reset_agent_config reset_cfg;

    	reset_sequencer reset_seqr;
    	reset_driver reset_drv;
    	reset_monitor reset_mon;

    	extern function new(string name = "reset_agent", uvm_component parent = null);
    	extern function void build_phase(uvm_phase phase);
    	extern function void connect_phase(uvm_phase phase);

endclass


function reset_agent::new(string name = "reset_agent", uvm_component parent = null);
    	super.new(name, parent);
endfunction


function void reset_agent::build_phase(uvm_phase phase);

    	super.build_phase(phase);

    	if (!uvm_config_db #(reset_agent_config)::get( this, "", "reset_agent_config", reset_cfg))
		`uvm_fatal("RESET_AGENT", "Unable to get reset_agent_config")

    	uvm_config_db #(reset_agent_config)::set( this, "*", "reset_agent_config", reset_cfg);

    	reset_mon = reset_monitor::type_id::create( "reset_mon", this);

    	if (reset_cfg.is_active == UVM_ACTIVE) 
	begin

        	reset_seqr = reset_sequencer::type_id::create("reset_seqr", this);
        	reset_drv = reset_driver::type_id::create("reset_drv", this);
    	end

endfunction


function void reset_agent::connect_phase(uvm_phase phase);

    	super.connect_phase(phase);

    	if (reset_cfg.is_active == UVM_ACTIVE) 
	begin
       		reset_drv.seq_item_port.connect(reset_seqr.seq_item_export);
    	end

endfunction
