class reset_trans extends uvm_sequence_item;

    	`uvm_object_utils(reset_trans)

    	rand bit reset;

    	function new(string name = "reset_trans");
        	super.new(name);
    	endfunction
endclass
