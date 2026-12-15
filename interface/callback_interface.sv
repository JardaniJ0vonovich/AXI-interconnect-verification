`timescale 1ns / 1ps
   interface axi_callback_interface(input bit clk);

       clocking call_drv_cb @(posedge clk);

       endclocking

       modport CALL_DRV_MP(clocking call_drv_cb);
    endinterface

