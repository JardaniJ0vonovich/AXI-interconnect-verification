class reset_sequencer extends uvm_sequencer #(axi_xtn);

    	`uvm_component_utils(reset_sequencer)

    	function new(string name = "reset_sequencer", uvm_component parent = null);
        	super.new(name, parent);
    	endfunction

endclass
