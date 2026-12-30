class slv_seqs extends uvm_sequence #(master_trans);

    	`uvm_object_utils(slv_seqs)

    	master_trans xtn;

    	function new(string name = "slv_seqs");
        	super.new(name);
    	endfunction


    	task body();

        	forever 
		begin

            		xtn = master_trans::type_id::create("xtn");

            		start_item(xtn);

            		if (!xtn.randomize())
                		`uvm_fatal("SLV_SEQS", "Slave transaction randomization failed")

            		finish_item(xtn);

        	end

    	endtask

endclass
