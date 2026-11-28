`timescale 1ns/1ps
module test;
  reg clk=0, write_enable=0;
  reg [3:0] address=0;
  reg [7:0] write_data=0;
  wire [7:0] read_data;
  circuit dut(.*);
  reg [7:0] model[0:15], expected;
  integer file, checks=0, i, j;
  task cycle(input integer addr, input integer we, input integer value);
    reg [7:0] previous;
    begin
      previous=read_data;
      address=addr[3:0]; write_enable=we[0]; write_data=value[7:0];
      #2;
      if (read_data !== previous) $fatal(1,"Read data changed without clock");
      if(we) begin model[addr]=write_data; expected=previous; end
      else expected=model[addr];
      clk=1; #2;
      if (read_data !== expected) $fatal(1,"Read data mismatch at %0d",addr);
      if(checks) $fwrite(file,",");
      $fwrite(file,"[%0d,%0d,%0d,",addr,we,value);
      if (^read_data === 1'bx) $fwrite(file,"null");
      else $fwrite(file,"%0d",read_data);
      $fwrite(file,"]");
      checks=checks+1;
      clk=0; #2;
    end
  endtask
  initial begin
    $dumpfile("trace.vcd"); $dumpvars(0,test);
    file=$fopen("vectors.json","w");
    if(!file) $fatal(1,"Cannot open vectors.json");
    $fwrite(file,"[");
    for(i=0;i<16;i=i+1) cycle(i,1,17+i*11);
    for(i=0;i<16;i=i+1) cycle(i,0,0);
    for(i=0;i<16;i=i+1) begin
      cycle(i,1,255-i);
      for(j=0;j<16;j=j+1) cycle(j,0,0);
    end
    $fdisplay(file,"]"); $fclose(file);
    $display("PASS: %0d clock cycles checking latency, hold and address isolation",checks); $finish;
  end
endmodule
