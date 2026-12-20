class reset_sequence extends uvm_sequence #(axi_xtn);

    	`uvm_object_utils(reset_sequence)

    	axi_xtn req;

    	function new(string name = "reset_sequence");
        	super.new(name);
    	endfunction

    	task body();

        	req = axi_xtn::type_id::create("req");

        	start_item(req);

        	if (!req.randomize() with { reset == 1'b0; })
            		`uvm_fatal("RESET_SEQ", "Reset randomization failed")

        	finish_item(req);

    	endtask

endclass
