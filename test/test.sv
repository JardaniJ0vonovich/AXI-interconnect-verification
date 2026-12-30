class base_test extends uvm_test;

    	`uvm_component_utils(base_test)

    	env_config          e_cfg;
    	env                 env_h;
    	reset_agent_config  reset_cfg;

    // Reset sequence
    	reset_sequence rst_seq;

    // Master 0 sequences
    	mstr_fixed_burst_seq fixed_seq_0;
    	mstr_incr_burst_seq  incr_seq_0;
    	mstr_wrap_burst_seq  wrap_seq_0;

    // Master 1 sequences
    	mstr_fixed_burst_seq fixed_seq_1;
    	mstr_incr_burst_seq  incr_seq_1;
    	mstr_wrap_burst_seq  wrap_seq_1;

	// Slave sequences
	slv_seqs slv_seq_0;
	slv_seqs slv_seq_1;
	slv_seqs slv_seq_2;


    	function new(string name = "base_test", uvm_component parent = null);
        	super.new(name, parent);
    	endfunction


    //================================================
    // BUILD PHASE
    //================================================

    	function void build_phase(uvm_phase phase);

        	super.build_phase(phase);

        	e_cfg = env_config::type_id::create("e_cfg");

        	e_cfg.no_of_masters = 2;
        	e_cfg.no_of_slaves  = 3;
		e_cfg.has_scoreboard = 0;

        	e_cfg.m_cfg = new[e_cfg.no_of_masters];
        	e_cfg.s_cfg = new[e_cfg.no_of_slaves];

        // MASTER CONFIGURATION
        	foreach(e_cfg.m_cfg[i]) 
		begin

            		e_cfg.m_cfg[i] = mstr_agent_config::type_id::create( $sformatf("m_cfg_%0d", i) );
            		e_cfg.m_cfg[i].is_active = UVM_ACTIVE;

        	end


        // SLAVE CONFIGURATION
        	foreach(e_cfg.s_cfg[i]) 
		begin

            			e_cfg.s_cfg[i] = slv_agent_config::type_id::create( $sformatf("s_cfg_%0d", i) );
            			e_cfg.s_cfg[i].is_active = UVM_ACTIVE;
        	
		end


        // RESET CONFIGURATION
        	reset_cfg = reset_agent_config::type_id::create("reset_cfg");

        	reset_cfg.is_active = UVM_ACTIVE;

        	if (!uvm_config_db #(virtual reset_interface)::get( this, "", "reset_interface", reset_cfg.reset_vif ))

            		`uvm_fatal("BASE_TEST", "Unable to get reset interface")


        	uvm_config_db #(reset_agent_config)::set( this, "env.reset_top", "reset_agent_config", reset_cfg );


        // ENVIRONMENT CONFIGURATION
        	uvm_config_db #(env_config)::set( this, "env", "env_config", e_cfg );

        // CREATE ENVIRONMENT
        	env_h = env::type_id::create("env", this);

    	endfunction



    //================================================
    // RUN PHASE
    //================================================

    	task run_phase(uvm_phase phase);

        	phase.raise_objection(this);


        //============================================
        // STEP 1: RESET
        //============================================

        	`uvm_info("BASE_TEST", "RESET SEQUENCE STARTED", UVM_LOW)

        	rst_seq = reset_sequence::type_id::create("rst_seq");

        	rst_seq.start( env_h.reset_top.reset_agt.reset_seqr );

        	`uvm_info("BASE_TEST", "RESET SEQUENCE COMPLETED", UVM_LOW)


        // Wait for reset recovery.
        // Replace with clock-based synchronization if needed.
        #100ns;


		`uvm_info("BASE_TEST", "STARTING SLAVE SEQUENCES", UVM_LOW)

		slv_seq_0 = slv_seqs::type_id::create("slv_seq_0");
		slv_seq_1 = slv_seqs::type_id::create("slv_seq_1");
		slv_seq_2 = slv_seqs::type_id::create("slv_seq_2");

		fork

    			slv_seq_0.start(env_h.slv_top[0].slv_agt.seqr);

    			slv_seq_1.start(env_h.slv_top[1].slv_agt.seqr);

    			slv_seq_2.start(env_h.slv_top[2].slv_agt.seqr);

		join_none



        //============================================
        // STEP 2: START MASTER SEQUENCES
        //============================================

        	`uvm_info("BASE_TEST", "STARTING MASTER TRANSACTIONS", UVM_LOW)


        	fork
            	begin

                	fixed_seq_0 = mstr_fixed_burst_seq::type_id::create( "fixed_seq_0" );

                	incr_seq_0 = mstr_incr_burst_seq::type_id::create( "incr_seq_0" );

                	wrap_seq_0 = mstr_wrap_burst_seq::type_id::create( "wrap_seq_0" );


                	`uvm_info("BASE_TEST", "MASTER 0 FIXED BURST", UVM_LOW)

                	fixed_seq_0.start( env_h.mstr_top[0].mstr_agt.seqr );


                	`uvm_info("BASE_TEST", "MASTER 0 INCR BURST", UVM_LOW)

                	incr_seq_0.start( env_h.mstr_top[0].mstr_agt.seqr );


                	`uvm_info("BASE_TEST", "MASTER 0 WRAP BURST", UVM_LOW)

                	wrap_seq_0.start( env_h.mstr_top[0].mstr_agt.seqr );

            	end


            	begin

                	fixed_seq_1 = mstr_fixed_burst_seq::type_id::create( "fixed_seq_1" );

                	incr_seq_1 = mstr_incr_burst_seq::type_id::create( "incr_seq_1" );

                	wrap_seq_1 = mstr_wrap_burst_seq::type_id::create( "wrap_seq_1" );

                	`uvm_info("BASE_TEST", "MASTER 1 FIXED BURST", UVM_LOW)

                	fixed_seq_1.start( env_h.mstr_top[1].mstr_agt.seqr );


                	`uvm_info("BASE_TEST", "MASTER 1 INCR BURST", UVM_LOW)

                	incr_seq_1.start( env_h.mstr_top[1].mstr_agt.seqr );


                	`uvm_info("BASE_TEST", "MASTER 1 WRAP BURST", UVM_LOW)

                	wrap_seq_1.start( env_h.mstr_top[1].mstr_agt.seqr );

            	end

        	join


        //============================================
        // STEP 3: WAIT FOR TRANSACTIONS TO COMPLETE
        //============================================

        `uvm_info("BASE_TEST",
                  "ALL MASTER SEQUENCES COMPLETED",
                  UVM_LOW)

        #100ns;


        phase.drop_objection(this);

    endtask



    //================================================
    // END OF ELABORATION
    //================================================

    function void end_of_elaboration_phase(uvm_phase phase);

        super.end_of_elaboration_phase(phase);

        uvm_top.print_topology();

    endfunction

endclass
