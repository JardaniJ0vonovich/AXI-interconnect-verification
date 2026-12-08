interface axi_master_interface(input logic ACLK);

    	logic ARESETn;

    	// WRITE ADDRESS CHANNEL (AW)
    	logic [7:0]  AWID;
    	logic [31:0] AWADDR;
    	logic [7:0]  AWLEN;
    	logic [2:0]  AWSIZE;
    	logic [1:0]  AWBURST;
    	logic        AWLOCK;
    	logic [3:0]  AWCACHE;
    	logic [2:0]  AWPROT;
    	logic [3:0]  AWQOS;
    	logic        AWUSER;
    	logic        AWVALID;
    	logic        AWREADY;

    	// WRITE DATA CHANNEL (W)
    	logic [31:0] WDATA;
    	logic [3:0]  WSTRB;
    	logic        WUSER;
    	logic        WLAST;
    	logic        WVALID;
    	logic        WREADY;

    	// WRITE RESPONSE CHANNEL (B)
    	logic [7:0] BID;
    	logic [1:0] BRESP;
    	logic       BUSER;
    	logic       BVALID;
    	logic       BREADY;

    	// READ ADDRESS CHANNEL (AR)
    	logic [7:0]  ARID;
    	logic [31:0] ARADDR;
    	logic [7:0]  ARLEN;
    	logic [2:0]  ARSIZE;
    	logic [1:0]  ARBURST;
    	logic        ARLOCK;
    	logic [3:0]  ARCACHE;
    	logic [2:0]  ARPROT;
    	logic [3:0]  ARQOS;
    	logic        ARUSER;
    	logic        ARVALID;
    	logic        ARREADY;

    	// READ DATA CHANNEL (R)
    	logic [7:0]  RID;
    	logic [31:0] RDATA;
    	logic [1:0]  RRESP;
    	logic        RUSER;
    	logic        RLAST;
    	logic        RVALID;
    	logic        RREADY;


    	clocking mast_drv_cb @(posedge ACLK);

        	default input #1 output #0;

        	output AWID, AWADDR, AWLEN, AWSIZE, AWBURST;
        	output AWLOCK, AWCACHE, AWPROT, AWQOS, AWUSER, AWVALID;

        	output WDATA, WSTRB, WUSER, WLAST, WVALID;

        	output BREADY;

        	output ARID, ARADDR, ARLEN, ARSIZE, ARBURST;
        	output ARLOCK, ARCACHE, ARPROT, ARQOS, ARUSER, ARVALID;

        	output RREADY;

        	input AWREADY;
        	input WREADY;

        	input BID, BRESP, BUSER, BVALID;

        	input ARREADY;

        	input RID, RDATA, RRESP, RUSER, RLAST, RVALID;

    	endclocking


    
    	modport MAST_DRV_MP ( clocking mast_drv_cb, input ACLK, input ARESETn );

endinterface
