class slv_driver extends uvm_driver;
    `uvm_component_utils(slv_driver)

    function new(string name = "slv_driver",uvm_component parent = null);
        super.new(name, parent);
    endfunction
endclass

class slave_driver extends uvm_driver#(master_trans);
        `uvm_component_utils(slave_driver)
        function new(string name="slave_driver",uvm_component parent);
                super.new(name,parent);
        endfunction

        virtual axi_slave_interface.SLV_DRV_MP sagt_vif;

        slave_config sagt_cfg;

        master_trans wraddr_q[$],wdata_q[$],bresp_q[$],rdaddr_q[$],rdata_q[$];
        //int w_mem[*];

        semaphore sem1=new();
        semaphore sem2=new();
        semaphore sem3=new(1);
        semaphore sem4=new(1);
        semaphore sem5=new(1);
        semaphore sem6=new(1);
        semaphore sem7=new(1);
        semaphore sem8=new();

        function void build_phase(uvm_phase phase);
                super.build_phase(phase);
                if(!uvm_config_db#(slave_config)::get(this,"","slave_config",sagt_cfg))
                        `uvm_fatal("SLAVE_DRIVER","this slave driver not getting config ");

        endfunction

        function void connect_phase(uvm_phase phase);
                super.connect_phase(phase);
                sagt_vif=sagt_cfg.sagt_vif;
        endfunction

        task run_phase(uvm_phase phase);
                forever
                begin
                        seq_item_port.get_next_item(req);
                        send_to_dut(req);
                        seq_item_port.item_done();
                end

        endtask


        task send_to_dut(master_trans mxtn);

                `uvm_info("SLAVE_TRANS",$sformatf("SLAVE driving data for the sequence %s",mxtn.sprint()),UVM_LOW);
              //  wraddr_q.push_back(mxtn);
                //wdata_q.push_back(mxtn);
                //bresp_q.push_back(mxtn);
               // rdaddr_q.push_back(mxtn);
                //rdata_q.push_back(mxtn);

                fork

                begin
                        sem4.get(1);
                        drive_write_address();
                        sem1.put(1);
                        sem4.put(1);
                end
                begin
                        sem1.get(1);
                        sem3.get(1);
                        drive_write_data(wdata_q.pop_front());
                        sem2.put(1);
                        sem3.put(1);
                end
                begin
                        sem2.get(1);
                        sem5.get(1);
                        drive_write_reponse(bresp_q.pop_front());
                        sem5.put(1);
                end
                begin
                        sem6.get(1);
                        drive_read_address();
                        sem8.put(1);
                        sem6.put(1);
                end
                begin
                        sem8.get(1);
                        sem7.get(1);
                        drive_read_data(rdata_q.pop_front());
                        sem7.put(1);
                end
                join_any
        endtask

        task drive_write_address();
                master_trans xtn;
                xtn=master_trans::type_id::create("xtn");

                sagt_vif.slv_drv_cb.AWREADY<=1'b1;
                @(sagt_vif.slv_drv_cb);
                wait(sagt_vif.slv_drv_cb.AWVALID);
                xtn.AWLEN=sagt_vif.slv_drv_cb.AWLEN;
                xtn.AWID=sagt_vif.slv_drv_cb.AWID;
                wdata_q.push_back(xtn);
                bresp_q.push_back(xtn);
                sagt_vif.slv_drv_cb.AWREADY<=1'b0;
                repeat($urandom_range(1,5))
                        @(sagt_vif.slv_drv_cb);

                `uvm_info("SLAVE_WRITE_ADDRESS",$sformatf("SLAVE driving data for the SLAVE_WRITE_ADDRESS %s",xtn.sprint()),UVM_LOW);


        task drive_read_address();
                master_trans rxtn;
                rxtn=master_trans::type_id::create("rxtn");

                sagt_vif.slv_drv_cb.ARREADY<=1'b1;
                @(sagt_vif.slv_drv_cb);
                wait(sagt_vif.slv_drv_cb.ARVALID);
                rxtn.ARLEN=sagt_vif.slv_drv_cb.ARLEN;
                rxtn.ARID=sagt_vif.slv_drv_cb.ARID;
                rdata_q.push_back(rxtn);
                sagt_vif.slv_drv_cb.AWREADY<=1'b0;
                repeat($urandom_range(1,5))
                        @(sagt_vif.slv_drv_cb);

                `uvm_info("SLAVE_READ_ADDRESS",$sformatf("SLAVE driving data for the SLAVE_READ_ADDRESS %s",rxtn.sprint()),UVM_LOW);



        endtask

        task drive_read_data(master_trans rxtn1);
                master_trans rxtn2;
                rxtn2=master_trans::type_id::create("rxtn2");
                rxtn2=new rxtn1;

                for(int i=0;i<(rxtn.ARLEN+1);i++)
                begin
                        sagt_vif.slv_drv_cb.RVALID<=1'b1;
                        sagt_vif.slv_drv_cb.RID<=rxtn2.ARID;
                        sagt_vif.slv_drv_cb.RUSER<=rxtn2.ARUSER;
                        sagt_vif.slv_drv_cb.RDATA<=$urandom;
                        sagt_vif.slv_drv_cb.RRESP<=1'b0;
                        if(i==(rxtn2.ARLEN))
                                sagt_vif.slv_drv_cb.RLAST<=1'b1;
                        else
                                sagt_vif.slv_drv_cb.RLAST<=1'b0;
                         @(sagt_vif.slv_drv_cb);
                        wait(sagt_vif.slv_drv_cb.RREADY)
                        sagt_vif.slv_drv_cb.RVALID<=1'b0;
                        sagt_vif.slv_drv_cb.RLAST<=1'b0;
                        repeat($urandom_range(1,5))
                                @(sagt_vif.slv_drv_cb);

                        `uvm_info("SLAVE_READ_DATA",$sformatf("SLAVE driving data for the SLAVE_READ_DATA %s",rxtn2.sprint()),UVM_LOW);
                end



        endtask


endclass


        endtask

        task drive_write_data(master_trans xtn);
                master_trans xtn1;
                xtn1=master_trans::type_id::create("xtn1");
                xtn1=new xtn;

                for(int i=0;i<(xtn1.AWLEN+1);i++)
                begin
                        sagt_vif.slv_drv_cb.WREADY<=1'b1;
                        @(sagt_vif.slv_drv_cb);
                        wait(sagt_vif.slv_drv_cb.WVALID);
                        sagt_vif.slv_drv_cb.WREADY<=1'b0;
                        repeat($urandom_range(1,5))
                                @(sagt_vif.slv_drv_cb);

                        `uvm_info("SLAVE_WRITE_DATA",$sformatf("SLAVE driving data for the SLAVE_WRITE_DATA %s",xtn.sprint()),UVM_LOW);

                end

        endtask

        task drive_write_reponse(master_trans xtn2);
                master_trans xtn3;
                xtn3=master_trans::type_id::create("xtn3");
                xtn3=new xtn2;

                sagt_vif.slv_drv_cb.BVALID<=1'b1;
                sagt_vif.slv_drv_cb.BID<=xtn3.AWID;
                sagt_vif.slv_drv_cb.BUSER<=xtn3.BUSER;
                sagt_vif.slv_drv_cb.BRESP<=1'b0;
                @(sagt_vif.slv_drv_cb);
                wait(sagt_vif.slv_drv_cb.BREADY);
                sagt_vif.slv_drv_cb.BVALID<=1'b0;
                repeat($urandom_range(1,5))
                                @(sagt_vif.slv_drv_cb);

                `uvm_info("SLAVE_WRITE_RESP",$sformatf("SLAVE driving data for the SLAVE_WRITE_RESPONSE %s",xtn3.sprint()),UVM_LOW);

        endtask

