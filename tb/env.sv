class env extends uvm_env;

    	`uvm_component_utils(env)

    	env_config e_cfg;

    	mstr_agent_top mstr_top[];
    	slv_agent_top  slv_top[];

    	reset_agent_top reset_top;

    	scoreboard sb;

    	function new(string name = "env", uvm_component parent = null);
        	super.new(name, parent);
    	endfunction


    	extern function void build_phase(uvm_phase phase);
    	extern function void connect_phase(uvm_phase phase);
endclass

function void env::build_phase(uvm_phase phase);

    	super.build_phase(phase);

    	if (!uvm_config_db #(env_config)::get( this, "", "env_config", e_cfg))
        	`uvm_fatal("ENV", "Unable to get env_config")
    
    	mstr_top = new[e_cfg.no_of_masters];
    	slv_top = new[e_cfg.no_of_slaves];

    	foreach(mstr_top[i]) 
	begin

        	uvm_config_db #(mstr_agent_config)::set( this, $sformatf("mstr_top_%0d", i), "mstr_agent_config", e_cfg.m_cfg[i] );

        	mstr_top[i] = mstr_agent_top::type_id::create( $sformatf("mstr_top_%0d", i), this );
    	end

    	foreach(slv_top[i]) 
	begin

        	uvm_config_db #(slv_agent_config)::set( this, $sformatf("slv_top_%0d", i), "slv_agent_config", e_cfg.s_cfg[i] );

        	slv_top[i] = slv_agent_top::type_id::create( $sformatf("slv_top_%0d", i), this );
    	end


    	reset_top = reset_agent_top::type_id::create( "reset_top", this );


    	if(e_cfg.has_scoreboard)
        	sb = scoreboard::type_id::create("sb", this);

endfunction


function void env::connect_phase(uvm_phase phase);

    	super.connect_phase(phase);

    	if(e_cfg.has_scoreboard) 
	begin
        	foreach(mstr_top[i]) 
		begin
            		mstr_top[i].mstr_agt.mstr_mon.monitor_port.connect( sb.mstr_imp[i] );
        	end

        	foreach(slv_top[i]) 
		begin
            		slv_top[i].slv_agt.slv_mon.monitor_port.connect( sb.slv_imp[i] );
        	end

    	end

endfunction

endclass
