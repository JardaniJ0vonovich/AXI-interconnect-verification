class reset_sequence extends uvm_sequence #(reset_trans);

    	`uvm_object_utils(reset_sequence)

    	function new(string name = "reset_sequence");
        	super.new(name);
    	endfunction

    	task body();

        // Assert reset
        	req = reset_trans::type_id::create("req");

        	start_item(req);

        	if (!req.randomize() with { reset == 1'b1; })
            		`uvm_fatal("RESET_SEQ", "Reset randomization failed")

        	finish_item(req);

        	// Deassert reset
        	req = reset_trans::type_id::create("req");

        	start_item(req);

        	if (!req.randomize() with { reset == 1'b0; })
            		`uvm_fatal("RESET_SEQ", "Reset randomization failed")

        	finish_item(req);

    	endtask

endclass
