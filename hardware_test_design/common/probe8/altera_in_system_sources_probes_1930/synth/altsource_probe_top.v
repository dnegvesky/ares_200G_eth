// (C) 2001-2026 Altera Corporation. All rights reserved.
// Your use of Altera Corporation's design tools, logic functions and other 
// software and tools, and its AMPP partner logic functions, and any output 
// files from any of the foregoing (including device programming or simulation 
// files), and any associated documentation or information are expressly subject 
// to the terms and conditions of the Altera Program License Subscription 
// Agreement, Altera IP License Agreement, or other applicable 
// license agreement, including, without limitation, that your use is for the 
// sole purpose of programming logic devices manufactured by Altera and sold by 
// Altera or its authorized distributors.  Please refer to the applicable 
// agreement for further details.


module altsource_probe_top
#(
    parameter lpm_type = "altsource_probe",     // required by the coding standard
    parameter lpm_hint = "UNUSED",              // required by the coding standard 

    parameter sld_auto_instance_index = "YES",  // Yes, if the instance index should be automatically assigned.
    parameter sld_instance_index = 0,           // unique identifier for the altsource_probe instance.
    parameter sld_node_info_parameter = 4746752 + sld_instance_index,   // The NODE ID to uniquely identify this node on the hub.  Type ID: 9 Version: 0 Inst: 0 MFG ID 110 -- ***NOTE*** this parameter cannot be called SLD_NODE_INFO or Quartus Standard will think it's an ISSP impl.
    parameter sld_ir_width = 4,                 
                                        
    parameter instance_id = "UNUSED",           // optional name for the instance.
    parameter probe_width = 1,                  // probe port width
    parameter source_width= 1,                  // source port width
    parameter source_initial_value = "0",       // initial source port value
    parameter enable_metastability = "NO"       // yes to add two register
)
(
    input [probe_width - 1 : 0] probe,       // probe inputs
    output [source_width - 1 : 0] source,    // source outputs
    input source_clk,                        // clock of the registers used to metastabilize the source output
    input tri1 source_ena                    // enable of the registers used to metastabilize the source output
);

    altsource_probe #(
        .lpm_type(lpm_type),
        .lpm_hint(lpm_hint),   
        .sld_auto_instance_index(sld_auto_instance_index),
        .sld_instance_index(sld_instance_index),
        .SLD_NODE_INFO(sld_node_info_parameter),
        .sld_ir_width(sld_ir_width),                          
        .instance_id(instance_id),
        .probe_width(probe_width),
        .source_width(source_width),
        .source_initial_value(source_initial_value),
        .enable_metastability(enable_metastability)
    )issp_impl
    (
        .probe(probe),
        .source(source),
        .source_clk(source_clk),
        .source_ena(source_ena)
    );
    
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "CtLcpgYfZsdvLy11xFGqWI1U+7Nh0hwrR8raYW0S2Bu6gL27JCAO43PfxIg7fxTDO4ddFg+c4J4GEkEdX0rEDLCifmqOSy/7vz/XSTJF35EtwVc1LFtdhxEAaye+SOuSVI0wt7o/7owz17sOzWZWOVg9dzX+bjgbd/KpqNcJi5gCWiBvtkXldKnTrxogSA/DkUqvL4SGiC0U0LbtBx0Zu0auRXdULIZ7NQbtGNeKzwAHKrcMJAS2Mt6ckEHVTfT57vQAG1MAs0jXNjNPWJQBfriTTKJ2Iic0068SVFK7LcK6T9zKnQlmdoknjRuBvBTEngPBJa1RO9wRDhKIewU70aHyCbfCCxDvqGXH+KVVjTtpGuC9+07QIRqmRg7p6VIKQtm7nCO8NHUxgjqDtvSSzC1qWQf2RpY3umb42d2fTX3qoAn+Y1wuOAZcai9Dbc8V7O+bx/a+Wm1DrUhCt19dDyabfCkKwLQ09QcUVwQt781LMnUsEn5Fz0po6+KKaxgrmxdJeSZASH8O09/uvFS1OfTPyyqGqxx8ghsH/w2aW51y7VNaZzsXImAdL3qSTVJldaZM3L2+npXImOsIS5DUYfpI5giKR2ru+t5iCd1ohDTAgHKKFsLP48Iu1xah4SLI2VokQdRCnrB+vxlJpO4IfXO+V16Mb17zNc/IDv8G0Oo/ktGdVJCskBecdy9pYrte3IgYbScklazEDJ594PAHOck5BC5JrSQU07gwRi4nECIPFHO6UEaMWUn1zpIipM7mSCQdvi9ZwwlkSAAXxF05R+qzyelGoMkZwTKVooDyP+xGZZUnglDZHhCgDAL2rMmVzIlE+A5gWYmNkJ7ZGE3BDq1f8VXZtOToocHLaVEvbrbLbUdNEG1paWxW36Al9gsgOqlaCy08NxcIXm+Qw6CDurZCeAM6goGf8d3tds4D+MiWRWBmQ51sRdGfa1pWxsrCDWt9MlA7Q00uAGRsWrewClgBDzgqurf7YPe3c7r6jsm7WjNmf6BOIDDRt9A8Wpq/"
`endif