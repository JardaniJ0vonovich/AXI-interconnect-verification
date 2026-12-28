class slv_monitor extends uvm_monitor;

    `uvm_component_utils(slv_monitor)

    // Slave configuration
    slv_agent_config slv_cfg;

    // Virtual interface
    virtual axi_slave_interface.SLV_MON_MP slv_if;

    // Analysis port
    uvm_analysis_port #(axi_xtn) monitor_port;

    // Write transaction tracking
    axi_xtn write_q[bit[7:0]];
    int write_beat_cnt[bit[7:0]];
    bit [7:0] write_id_order[$];

    // Read transaction tracking
    axi_xtn read_q[bit[7:0]];
    int read_beat_cnt[bit[7:0]];


    // Constructor
    function new(string name = "slv_monitor",
                 uvm_component parent = null);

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


// ==================================================
// BUILD PHASE
// ==================================================

function void slv_monitor::build_phase(uvm_phase phase);

    super.build_phase(phase);

    if (!uvm_config_db #(slv_agent_config)::get(
        this, "", "slv_agent_config", slv_cfg))

        `uvm_fatal("SLV_MON",
                   "Missing slv_agent_config")

endfunction


// ==================================================
// CONNECT PHASE
// ==================================================

function void slv_monitor::connect_phase(uvm_phase phase);

    super.connect_phase(phase);

    slv_if = slv_cfg.slv_if;

endfunction


// ==================================================
// RUN PHASE
// ==================================================

task slv_monitor::run_phase(uvm_phase phase);

    super.run_phase(phase);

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

task slv_monitor::collect_aw();

    axi_xtn xtn;

    forever begin

        @(slv_if.slv_mon_cb);

        if (slv_if.slv_mon_cb.AWVALID &&
            slv_if.slv_mon_cb.AWREADY) begin

            xtn = axi_xtn::type_id::create("xtn");

            xtn.AWID    = slv_if.slv_mon_cb.AWID;
            xtn.AWADDR  = slv_if.slv_mon_cb.AWADDR;
            xtn.AWLEN   = slv_if.slv_mon_cb.AWLEN;
            xtn.AWSIZE  = slv_if.slv_mon_cb.AWSIZE;
            xtn.AWBURST = slv_if.slv_mon_cb.AWBURST;

            xtn.AWLOCK  = slv_if.slv_mon_cb.AWLOCK;
            xtn.AWCACHE = slv_if.slv_mon_cb.AWCACHE;
            xtn.AWPROT  = slv_if.slv_mon_cb.AWPROT;
            xtn.AWQOS   = slv_if.slv_mon_cb.AWQOS;
            xtn.AWUSER  = slv_if.slv_mon_cb.AWUSER;

            // Allocate write data arrays
            xtn.WDATA = new[xtn.AWLEN + 1];
            xtn.WSTRB = new[xtn.AWLEN + 1];

            write_q[xtn.AWID] = xtn;

            write_beat_cnt[xtn.AWID] = 0;

            write_id_order.push_back(xtn.AWID);

            `uvm_info("SLV_MON",
                      $sformatf("WRITE ADDRESS ACCEPTED: ID=%0d ADDR=%h",
                                xtn.AWID, xtn.AWADDR),
                      UVM_MEDIUM)

        end

    end

endtask


// ==================================================
// WRITE DATA CHANNEL
// ==================================================

task slv_monitor::collect_w();

    bit [7:0] id;
    int beat;

    forever begin

        @(slv_if.slv_mon_cb);

        if (slv_if.slv_mon_cb.WVALID &&
            slv_if.slv_mon_cb.WREADY) begin

            if (write_id_order.size() == 0)

                `uvm_fatal("SLV_MON",
                           "No write address available for W channel")

            // AXI4 does not contain WID.
            // Associate W data with the oldest AW transaction.

            id = write_id_order[0];

            beat = write_beat_cnt[id];

            if (beat >= write_q[id].WDATA.size())

                `uvm_fatal("SLV_MON",
                           "Write beat exceeds expected burst length")

            write_q[id].WDATA[beat] =
                slv_if.slv_mon_cb.WDATA;

            write_q[id].WSTRB[beat] =
                slv_if.slv_mon_cb.WSTRB;

            write_q[id].WLAST =
                slv_if.slv_mon_cb.WLAST;

            write_beat_cnt[id]++;

            if (slv_if.slv_mon_cb.WLAST) begin

                if (write_beat_cnt[id] !=
                    (write_q[id].AWLEN + 1))

                    `uvm_error("SLV_MON",
                               "WLAST received at unexpected beat")

                write_id_order.pop_front();

            end

        end

    end

endtask


// ==================================================
// WRITE RESPONSE CHANNEL
// ==================================================

task slv_monitor::collect_b();

    axi_xtn xtn;
    bit [7:0] id;

    forever begin

        @(slv_if.slv_mon_cb);

        if (slv_if.slv_mon_cb.BVALID &&
            slv_if.slv_mon_cb.BREADY) begin

            id = slv_if.slv_mon_cb.BID;

            if (!write_q.exists(id))

                `uvm_fatal("SLV_MON",
                           "B response received for unknown BID")

            xtn = write_q[id];

            xtn.BID   = slv_if.slv_mon_cb.BID;
            xtn.BRESP = slv_if.slv_mon_cb.BRESP;
            xtn.BUSER = slv_if.slv_mon_cb.BUSER;
            xtn.BVALID = slv_if.slv_mon_cb.BVALID;

            `uvm_info("SLV_MON",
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

task slv_monitor::collect_ar();

    axi_xtn rxtn;

    forever begin

        @(slv_if.slv_mon_cb);

        if (slv_if.slv_mon_cb.ARVALID &&
            slv_if.slv_mon_cb.ARREADY) begin

            rxtn = axi_xtn::type_id::create("rxtn");

            rxtn.ARID    = slv_if.slv_mon_cb.ARID;
            rxtn.ARADDR  = slv_if.slv_mon_cb.ARADDR;
            rxtn.ARLEN   = slv_if.slv_mon_cb.ARLEN;
            rxtn.ARSIZE  = slv_if.slv_mon_cb.ARSIZE;
            rxtn.ARBURST = slv_if.slv_mon_cb.ARBURST;

            rxtn.ARLOCK  = slv_if.slv_mon_cb.ARLOCK;
            rxtn.ARCACHE = slv_if.slv_mon_cb.ARCACHE;
            rxtn.ARPROT  = slv_if.slv_mon_cb.ARPROT;
            rxtn.ARQOS   = slv_if.slv_mon_cb.ARQOS;
            rxtn.ARUSER  = slv_if.slv_mon_cb.ARUSER;

            // Allocate read data arrays
            rxtn.RDATA = new[rxtn.ARLEN + 1];
            rxtn.RRESP = new[rxtn.ARLEN + 1];

            read_q[rxtn.ARID] = rxtn;

            read_beat_cnt[rxtn.ARID] = 0;

            `uvm_info("SLV_MON",
                      $sformatf("READ ADDRESS ACCEPTED: ID=%0d ADDR=%h",
                                rxtn.ARID, rxtn.ARADDR),
                      UVM_MEDIUM)

        end

    end

endtask


// ==================================================
// READ DATA CHANNEL
// ==================================================

task slv_monitor::collect_r();

    axi_xtn rxtn;

    int beat;

    bit [7:0] id;

    forever begin

        @(slv_if.slv_mon_cb);

        if (slv_if.slv_mon_cb.RVALID &&
            slv_if.slv_mon_cb.RREADY) begin

            id = slv_if.slv_mon_cb.RID;

            if (!read_q.exists(id))

                `uvm_fatal("SLV_MON",
                           "Read data received for unknown RID")

            rxtn = read_q[id];

            beat = read_beat_cnt[id];

            if (beat >= rxtn.RDATA.size())

                `uvm_fatal("SLV_MON",
                           "Read beat exceeds expected burst length")

            rxtn.RDATA[beat] =
                slv_if.slv_mon_cb.RDATA;

            rxtn.RRESP[beat] =
                slv_if.slv_mon_cb.RRESP;

            rxtn.RLAST =
                slv_if.slv_mon_cb.RLAST;

            rxtn.RUSER =
                slv_if.slv_mon_cb.RUSER;

            read_beat_cnt[id]++;

            if (slv_if.slv_mon_cb.RLAST) begin

                if (read_beat_cnt[id] !=
                    (rxtn.ARLEN + 1))

                    `uvm_error("SLV_MON",
                               "RLAST received at unexpected beat")

                `uvm_info("SLV_MON",
                          $sformatf("READ TRANSACTION COMPLETED\n%s",
                                    rxtn.sprint()),
                          UVM_MEDIUM)

                monitor_port.write(rxtn);

                read_q.delete(id);

                read_beat_cnt.delete(id);

            end

        end

    end

endtask
