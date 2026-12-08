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
    	sem  = new(1);
    	sem1 = new(1);
    	sem2 = new(1);
    	sem3 = new(1);
    	sem4 = new(1);
    	sem5 = new(1);
    	sem6 = new(1);
    	sem7 = new(1);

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


