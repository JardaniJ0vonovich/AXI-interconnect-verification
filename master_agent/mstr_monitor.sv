class mstr_monitor extends uvm_monitor;

    	`uvm_component_utils(mstr_monitor)

    	mstr_agent_config mstr_cfg;

    	virtual axi_master_interface.MAST_MON_MP mstr_if;

    	uvm_analysis_port #(axi_xtn) monitor_port;

    	axi_xtn write_q [bit[7:0]];
    	int write_beat_cnt [bit[7:0]];
    	bit [7:0] write_id_order[$];


    	axi_xtn read_q [bit[7:0]];
    	int read_beat_cnt [bit[7:0]];


    	function new(string name = "mstr_monitor", uvm_component parent = null);

        	super.new(name, parent);
        	monitor_port = new("monitor_port", this);

    	endfunction

    	extern function void build_phase(uvm_phase phase);
    	extern function void connect_phase(uvm_phase phase);
    	extern task run_phase(uvm_phase phase);
    	extern task collect_aw();
    	extern task collect_w();
    	extern task collect_b();
    	extern task collect_ar();
    	extern task collect_r();
endclass


function void mstr_monitor::build_phase(uvm_phase phase);

    	super.build_phase(phase);
    	if (!uvm_config_db #(mstr_agent_config)::get( this, "", "mstr_agent_config", mstr_cfg))
		`uvm_fatal("MSTR_MON", "Missing mstr_agent_config")
endfunction

function void mstr_monitor::connect_phase(uvm_phase phase);

    	super.connect_phase(phase);
    	mstr_if = mstr_cfg.mstr_if;

endfunction

task mstr_monitor::run_phase(uvm_phase phase);

    	fork
        	collect_aw();
        	collect_w();
        	collect_b();
        	collect_ar();
        	collect_r();
    	join

endtask


// ==================================================
// WRITE ADDRESS CHANNEL
// ==================================================

task mstr_monitor::collect_aw();

    	axi_xtn xtn;

    	forever 
	begin

        	@(mstr_if.mast_mon_cb);

        	if (mstr_if.mast_mon_cb.AWVALID && mstr_if.mast_mon_cb.AWREADY) 
		begin

            		xtn = axi_xtn::type_id::create("wr_xtn");

            		xtn.AWID    = mstr_if.mast_mon_cb.AWID;
            		xtn.AWADDR  = mstr_if.mast_mon_cb.AWADDR;
           	 	xtn.AWLEN   = mstr_if.mast_mon_cb.AWLEN;
            		xtn.AWSIZE  = mstr_if.mast_mon_cb.AWSIZE;
            		xtn.AWBURST = mstr_if.mast_mon_cb.AWBURST;

            		xtn.AWLOCK  = mstr_if.mast_mon_cb.AWLOCK;
            		xtn.AWCACHE = mstr_if.mast_mon_cb.AWCACHE;
            		xtn.AWPROT  = mstr_if.mast_mon_cb.AWPROT;
            		xtn.AWQOS   = mstr_if.mast_mon_cb.AWQOS;
            		xtn.AWUSER  = mstr_if.mast_mon_cb.AWUSER;

            		xtn.WDATA = new[xtn.AWLEN + 1];
            		xtn.WSTRB = new[xtn.AWLEN + 1];

            		write_q[xtn.AWID] = xtn;

            		write_beat_cnt[xtn.AWID] = 0;

            		write_id_order.push_back(xtn.AWID);

            		`uvm_info("MSTR_MON", $sformatf("WRITE ADDRESS ACCEPTED: ID=%0d ADDR=%h", xtn.AWID, xtn.AWADDR), UVM_MEDIUM)

        	end

    	end
endtask


// ==================================================
// WRITE DATA CHANNEL
// ==================================================

task mstr_monitor::collect_w();

    bit [7:0] id;
    int beat;

    forever begin

        @(mstr_if.mast_mon_cb);

        if (mstr_if.mast_mon_cb.WVALID &&
            mstr_if.mast_mon_cb.WREADY) begin

            if (write_id_order.size() == 0)

                `uvm_fatal("MSTR_MON",
                           "W channel handshake without an accepted AW")

            // AXI4 does not have WID.
            // Associate W beats with the oldest AW transaction.

            id = write_id_order[0];

            beat = write_beat_cnt[id];

            if (beat >= write_q[id].WDATA.size())

                `uvm_fatal("MSTR_MON",
                           "Write beat count exceeds expected burst length")

            write_q[id].WDATA[beat] =
                mstr_if.mast_mon_cb.WDATA;

            write_q[id].WSTRB[beat] =
                mstr_if.mast_mon_cb.WSTRB;

            write_beat_cnt[id]++;

            if (mstr_if.mast_mon_cb.WLAST) begin

                if (write_beat_cnt[id] !=
                    (write_q[id].AWLEN + 1))

                    `uvm_error("MSTR_MON",
                               "WLAST received at unexpected beat")

                write_id_order.pop_front();

            end

        end

    end

endtask


// ==================================================
// WRITE RESPONSE CHANNEL
// ==================================================

task mstr_monitor::collect_b();

    axi_xtn xtn;
    bit [7:0] id;

    forever begin

        @(mstr_if.mast_mon_cb);

        if (mstr_if.mast_mon_cb.BVALID &&
            mstr_if.mast_mon_cb.BREADY) begin

            id = mstr_if.mast_mon_cb.BID;

            if (!write_q.exists(id))

                `uvm_fatal("MSTR_MON",
                           "B response received for unknown BID")

            xtn = write_q[id];

            xtn.BID = mstr_if.mast_mon_cb.BID;
            xtn.BRESP = mstr_if.mast_mon_cb.BRESP;
            xtn.BUSER = mstr_if.mast_mon_cb.BUSER;
            xtn.BVALID = mstr_if.mast_mon_cb.BVALID;

            `uvm_info("MSTR_MON",
                      $sformatf("WRITE TRANSACTION COMPLETED\n%s",
                                xtn.sprint()),
                      UVM_MEDIUM)

            monitor_port.write(xtn);

            write_q.delete(id);
            write_beat_cnt.delete(id);

        end

    end

endtask


// ==================================================
// READ ADDRESS CHANNEL
// ==================================================

task mstr_monitor::collect_ar();

    axi_xtn xtn;

    forever begin

        @(mstr_if.mast_mon_cb);

        if (mstr_if.mast_mon_cb.ARVALID &&
            mstr_if.mast_mon_cb.ARREADY) begin

            xtn = axi_xtn::type_id::create("rd_xtn");

            xtn.ARID    = mstr_if.mast_mon_cb.ARID;
            xtn.ARADDR  = mstr_if.mast_mon_cb.ARADDR;
            xtn.ARLEN   = mstr_if.mast_mon_cb.ARLEN;
            xtn.ARSIZE  = mstr_if.mast_mon_cb.ARSIZE;
            xtn.ARBURST = mstr_if.mast_mon_cb.ARBURST;

            xtn.ARLOCK  = mstr_if.mast_mon_cb.ARLOCK;
            xtn.ARCACHE = mstr_if.mast_mon_cb.ARCACHE;
            xtn.ARPROT  = mstr_if.mast_mon_cb.ARPROT;
            xtn.ARQOS   = mstr_if.mast_mon_cb.ARQOS;
            xtn.ARUSER  = mstr_if.mast_mon_cb.ARUSER;

            xtn.RDATA = new[xtn.ARLEN + 1];
            xtn.RRESP = new[xtn.ARLEN + 1];

            read_q[xtn.ARID] = xtn;

            read_beat_cnt[xtn.ARID] = 0;

            `uvm_info("MSTR_MON",
                      $sformatf("READ ADDRESS ACCEPTED: ID=%0d ADDR=%h",
                                xtn.ARID, xtn.ARADDR),
                      UVM_MEDIUM)

        end

    end

endtask


// ==================================================
// READ DATA CHANNEL
// ==================================================

task mstr_monitor::collect_r();

    axi_xtn xtn;

    int beat;

    bit [7:0] id;

    forever begin

        @(mstr_if.mast_mon_cb);

        if (mstr_if.mast_mon_cb.RVALID &&
            mstr_if.mast_mon_cb.RREADY) begin

            id = mstr_if.mast_mon_cb.RID;

            if (!read_q.exists(id))

                `uvm_fatal("MSTR_MON",
                           "R channel received data for unknown RID")

            xtn = read_q[id];

            beat = read_beat_cnt[id];

            if (beat >= xtn.RDATA.size())

                `uvm_fatal("MSTR_MON",
                           "Read beat count exceeds expected burst length")

            xtn.RDATA[beat] =
                mstr_if.mast_mon_cb.RDATA;

            xtn.RRESP[beat] =
                mstr_if.mast_mon_cb.RRESP;

            read_beat_cnt[id]++;

            if (mstr_if.mast_mon_cb.RLAST) begin

                if (read_beat_cnt[id] !=
                    (xtn.ARLEN + 1))

                    `uvm_error("MSTR_MON",
                               "RLAST received at unexpected beat")

                `uvm_info("MSTR_MON",
                          $sformatf("READ TRANSACTION COMPLETED\n%s",
                                    xtn.sprint()),
                          UVM_MEDIUM)

                monitor_port.write(xtn);

                read_q.delete(id);
                read_beat_cnt.delete(id);

            end

        end

    end

endtask
