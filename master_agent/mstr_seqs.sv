class mstr_seqs extends uvm_sequence #(axi_xtn);
	`uvm_object_utils(mstr_seqs)

    	function new(string name = "mstr_seqs");
        	super.new(name);
    	endfunction
endclass

//RESET SEQ


class mstr_reset_seq extends mstr_seqs;

	`uvm_object_utils(mstr_reset_seq)

    	function new(string name = "mstr_reset_seq");
        	super.new(name);
    	endfunction

    	task body();

        	req = axi_xtn::type_id::create("req");
        	start_item(req);
        	assert (req.randomize() with {reset = 1'b0; })
        	finish_item(req);

    	endtask

endclass


//FIXED BURST


class mstr_fixed_burst_seq extends mstr_seqs;

    	`uvm_object_utils(mstr_fixed_burst_seq)

    	function new(string name = "mstr_fixed_burst_seq");
        	super.new(name);
    	endfunction

    	task body();

        	repeat (10) 
		begin

            		req = axi_xtn::type_id::create("req");
            	
			start_item(req);
            		assert(req.randomize() with { AWBURST == 0; ARBURST == 0; })
            		finish_item(req);

        	end

    	endtask

endclass

//INCRE BURST


class mstr_incr_burst_seq extends mstr_seqs;

    	`uvm_object_utils(mstr_incr_burst_seq)

    	function new(string name = "mstr_incr_burst_seq");
        	super.new(name);
    	endfunction

    	task body();

        	repeat (10) 
		begin

            		req = axi_xtn::type_id::create("req");

            		start_item(req);
            		assert (req.randomize() with { AWBURST == 1; ARBURST == 1; })
            		finish_item(req);

        	end

    	endtask

endclass


//WRAP BURST


class mstr_wrap_burst_seq extends mstr_seqs;

    	`uvm_object_utils(mstr_wrap_burst_seq)

    	function new(string name = "mstr_wrap_burst_seq");
        	super.new(name);
    	endfunction

    	task body();

        	repeat (10) 
		begin

            		req = axi_xtn::type_id::create("req");

            		start_item(req);
            		assert (req.randomize() with { AWBURST == 2; ARBURST == 2; })
            		finish_item(req);

        	end

    	endtask

endclass
