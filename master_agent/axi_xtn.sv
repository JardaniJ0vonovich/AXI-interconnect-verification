class axi_xtn extends uvm_sequence_item;

    	`uvm_object_utils(axi_xtn)

 	// Properties
    	
    	rand bit reset;

   	// Write Address Channel
   
    	rand bit [7:0]  AWID;
    	rand bit [31:0] AWADDR;
    	rand bit [7:0]  AWLEN;
    	rand bit [2:0]  AWSIZE;
    	rand bit [1:0]  AWBURST;
    	rand bit        AWLOCK;
    	rand bit [3:0]  AWCACHE;
    	rand bit [2:0]  AWPROT;
    	rand bit [3:0]  AWQOS;
    	rand bit        AWUSER;
    	rand bit        AWVALID;
    	rand bit        AWREADY;

    
    	// Write Data Channel
  
    	rand bit [31:0] WDATA[];
        bit 	 [3:0]  WSTRB[];
    	rand bit        WUSER;
        bit    	        WLAST;
        bit             WVALID;
        bit             WREADY;

    
    	// Write Response Channel
    
    	rand bit [7:0] BID;
    	rand bit [1:0] BRESP;
    	rand bit       BUSER;
        bit  	       BVALID;
        bit 	       BREADY;

 
    	// Read Address Channel
    
    	rand bit [7:0]  ARID;
    	rand bit [31:0] ARADDR;
    	rand bit [7:0]  ARLEN;
    	rand bit [2:0]  ARSIZE;
    	rand bit [1:0]  ARBURST;
    	rand bit        ARLOCK;
    	rand bit [3:0]  ARCACHE;
    	rand bit [2:0]  ARPROT;
    	rand bit [3:0]  ARQOS;
    	rand bit        ARUSER;
    	rand bit        ARVALID;
    	rand bit        ARREADY;

  
    	// Read Data Channel
    
    	rand bit [7:0]  RID;
    	rand bit [31:0] RDATA[];
    	rand bit [1:0]  RRESP[];
    	rand bit        RUSER;
        bit	        RLAST;
        bit 	        RVALID;
        bit	        RREADY;

   
    	// Local Variables
    
    	bit [31:0] w_addr[];
    	bit [31:0] r_addr[];

    	rand bit [1:0] read_slave;
    	rand bit [1:0] write_slave;


    	// Constructor
    
    	function new(string name = "axi_xtn");
        	super.new(name);
    	endfunction


    // --------------------------------
    // Basic Constraints
    // --------------------------------

    constraint valid_reset {
        reset == 1'b1;
    }

    constraint valid_AWVALID {
        AWVALID dist {1 := 499, 0 := 1};
    }

    constraint valid_ARVALID {
        ARVALID dist {1 := 499, 0 := 1};
    }

    constraint valid_slave {
        read_slave inside {[0:2]};
        write_slave inside {[0:2]};
    }


    // --------------------------------
    // ID Constraints
    // --------------------------------

    constraint valid_R_ID {
        ARID inside {[1:255]};
        RID == ARID;
    }


    // --------------------------------
    // USER Constraints
    // --------------------------------

    constraint valid_AWUSER {
        AWUSER == 0;
        WUSER == AWUSER;
        BUSER == AWUSER;
    }

    constraint valid_ARUSER {
        ARUSER == 0;
        RUSER == ARUSER;
    }


    // --------------------------------
    // Burst Constraints
    // --------------------------------

    constraint valid_AWBurst {
        AWBURST inside {0, 1, 2};
    }

    constraint valid_ARBurst {
        ARBURST inside {0, 1, 2};
    }


    // --------------------------------
    // Write Burst Length
    // --------------------------------

    constraint valid_AW_Length {

        if (AWBURST == 0)
            AWLEN inside {[0:15]};

        else if (AWBURST == 1)
            AWLEN inside {[0:255]};

        else if (AWBURST == 2)
            AWLEN inside {1, 3, 7, 15};
    }


    // --------------------------------
    // Read Burst Length
    // --------------------------------

    constraint valid_AR_Length {

        if (ARBURST == 0)
            ARLEN inside {[0:15]};

        else if (ARBURST == 1)
            ARLEN inside {[0:255]};

        else if (ARBURST == 2)
            ARLEN inside {1, 3, 7, 15};
    }


    // --------------------------------
    // Data Size Constraints
    // 32-bit data bus = maximum 4 bytes
    // --------------------------------

    constraint valid_AWSize {
        AWSIZE inside {[0:2]};
    }

    constraint valid_ARSize {
        ARSIZE inside {[0:2]};
    }


    // --------------------------------
    // Dynamic Array Size Constraints
    // --------------------------------

    constraint valid_WDATA_SIZE {
        WDATA.size() == int'(AWLEN) + 1;
    }

    constraint valid_RDATA_SIZE {
        RDATA.size() == int'(ARLEN) + 1;
    }

    constraint valid_RRESP_SIZE {
        RRESP.size() == RDATA.size();
    }


    // --------------------------------
    // Address Constraints
    // Three slave address regions
    // --------------------------------

    constraint valid_AWADDR {

        if (write_slave == 0)
            AWADDR inside {[32'h4000_0000:32'h4000_0FFF]};

        else if (write_slave == 1)
            AWADDR inside {[32'h4000_1000:32'h4000_1FFF]};

        else if (write_slave == 2)
            AWADDR inside {[32'h4000_2000:32'h4000_2FFF]};
    }


    constraint valid_ARADDR {

        if (read_slave == 0)
            ARADDR inside {[32'h4000_0000:32'h4000_0FFF]};

        else if (read_slave == 1)
            ARADDR inside {[32'h4000_1000:32'h4000_1FFF]};

        else if (read_slave == 2)
            ARADDR inside {[32'h4000_2000:32'h4000_2FFF]};
    }


    // --------------------------------
    // Burst Address Alignment
    // --------------------------------

    constraint valid_Burst_AWADDR {

        if (AWBURST == 2) {
            if (AWSIZE == 1)
                AWADDR % 2 == 0;

            else if (AWSIZE == 2)
                AWADDR % 4 == 0;
        }
    }


    constraint valid_Burst_ARADDR {

        if (ARBURST == 2) {
            if (ARSIZE == 1)
                ARADDR % 2 == 0;

            else if (ARSIZE == 2)
                ARADDR % 4 == 0;
        }
    }


    // --------------------------------
    // Post Randomize
    // --------------------------------

    function void post_randomize();

        int unsigned beat_bytes;
        int unsigned burst_bytes;
        int unsigned wrap_base;

        // Allocate WSTRB array
        WSTRB = new[WDATA.size()];

        foreach (WSTRB[i])
            WSTRB[i] = 4'b1111;

        // Calculate write addresses
        w_addr = new[WDATA.size()];

        beat_bytes = 1 << AWSIZE;
        burst_bytes = (int'(AWLEN) + 1) * beat_bytes;

        if (AWBURST == 0) begin

            foreach (w_addr[i])
                w_addr[i] = AWADDR;

        end

        else if (AWBURST == 1) begin

            foreach (w_addr[i])
                w_addr[i] = AWADDR + (i * beat_bytes);

        end

        else if (AWBURST == 2) begin

            wrap_base = (AWADDR / burst_bytes) * burst_bytes;

            foreach (w_addr[i])
                w_addr[i] =
                    wrap_base +
                    ((AWADDR - wrap_base + (i * beat_bytes))
                    % burst_bytes);

        end


        // Calculate read addresses
        r_addr = new[RDATA.size()];

        beat_bytes = 1 << ARSIZE;
        burst_bytes = (int'(ARLEN) + 1) * beat_bytes;

        if (ARBURST == 0) begin

            foreach (r_addr[i])
                r_addr[i] = ARADDR;

        end

        else if (ARBURST == 1) begin

            foreach (r_addr[i])
                r_addr[i] = ARADDR + (i * beat_bytes);

        end

        else if (ARBURST == 2) begin

            wrap_base = (ARADDR / burst_bytes) * burst_bytes;

            foreach (r_addr[i])
                r_addr[i] =
                    wrap_base +
                    ((ARADDR - wrap_base + (i * beat_bytes))
                    % burst_bytes);

        end

    endfunction


    // --------------------------------
    // do_print()
    // --------------------------------

    function void do_print(uvm_printer printer);

        super.do_print(printer);

        printer.print_field("reset", reset, 1, UVM_DEC);

        printer.print_field("AWID", AWID, 8, UVM_DEC);
        printer.print_field("AWADDR", AWADDR, 32, UVM_HEX);
        printer.print_field("AWLEN", AWLEN, 8, UVM_DEC);
        printer.print_field("AWSIZE", AWSIZE, 3, UVM_DEC);
        printer.print_field("AWBURST", AWBURST, 2, UVM_DEC);
        printer.print_field("AWLOCK", AWLOCK, 1, UVM_DEC);
        printer.print_field("AWCACHE", AWCACHE, 4, UVM_DEC);
        printer.print_field("AWPROT", AWPROT, 3, UVM_DEC);
        printer.print_field("AWQOS", AWQOS, 4, UVM_DEC);
        printer.print_field("AWUSER", AWUSER, 1, UVM_DEC);
        printer.print_field("AWVALID", AWVALID, 1, UVM_DEC);
        printer.print_field("AWREADY", AWREADY, 1, UVM_DEC);

        foreach (w_addr[i])
            printer.print_field(
                $sformatf("w_addr[%0d]", i),
                w_addr[i], 32, UVM_HEX);

        foreach (WDATA[i])
            printer.print_field(
                $sformatf("WDATA[%0d]", i),
                WDATA[i], 32, UVM_HEX);

        foreach (WSTRB[i])
            printer.print_field(
                $sformatf("WSTRB[%0d]", i),
                WSTRB[i], 4, UVM_BIN);

        printer.print_field("WUSER", WUSER, 1, UVM_DEC);
        printer.print_field("WLAST", WLAST, 1, UVM_DEC);
        printer.print_field("WVALID", WVALID, 1, UVM_DEC);
        printer.print_field("WREADY", WREADY, 1, UVM_DEC);

        printer.print_field("BID", BID, 8, UVM_DEC);
        printer.print_field("BRESP", BRESP, 2, UVM_DEC);
        printer.print_field("BUSER", BUSER, 1, UVM_DEC);
        printer.print_field("BVALID", BVALID, 1, UVM_DEC);
        printer.print_field("BREADY", BREADY, 1, UVM_DEC);

        printer.print_field("ARID", ARID, 8, UVM_DEC);
        printer.print_field("ARADDR", ARADDR, 32, UVM_HEX);
        printer.print_field("ARLEN", ARLEN, 8, UVM_DEC);
        printer.print_field("ARSIZE", ARSIZE, 3, UVM_DEC);
        printer.print_field("ARBURST", ARBURST, 2, UVM_DEC);
        printer.print_field("ARLOCK", ARLOCK, 1, UVM_DEC);
        printer.print_field("ARCACHE", ARCACHE, 4, UVM_DEC);
        printer.print_field("ARPROT", ARPROT, 3, UVM_DEC);
        printer.print_field("ARQOS", ARQOS, 4, UVM_DEC);
        printer.print_field("ARUSER", ARUSER, 1, UVM_DEC);
        printer.print_field("ARVALID", ARVALID, 1, UVM_DEC);
        printer.print_field("ARREADY", ARREADY, 1, UVM_DEC);

        foreach (r_addr[i])
            printer.print_field(
                $sformatf("r_addr[%0d]", i),
                r_addr[i], 32, UVM_HEX);

        foreach (RDATA[i])
            printer.print_field(
                $sformatf("RDATA[%0d]", i),
                RDATA[i], 32, UVM_HEX);

        foreach (RRESP[i])
            printer.print_field(
                $sformatf("RRESP[%0d]", i),
                RRESP[i], 2, UVM_DEC);

        printer.print_field("RID", RID, 8, UVM_DEC);
        printer.print_field("RUSER", RUSER, 1, UVM_DEC);
        printer.print_field("RLAST", RLAST, 1, UVM_DEC);
        printer.print_field("RVALID", RVALID, 1, UVM_DEC);
        printer.print_field("RREADY", RREADY, 1, UVM_DEC);

        printer.print_field("read_slave", read_slave, 2, UVM_DEC);
        printer.print_field("write_slave", write_slave, 2, UVM_DEC);

    endfunction

endclass
