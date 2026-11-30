module dff (
    input D,
    input CLK,
    input PRE,
    input CLR,
    output reg Q
);

always @(negedge CLK  or negedge CLR or negedge PRE) begin
if (!CLR)
    Q <= 1'b0;
else if (!PRE)
    Q <= 1'b1;
else
    Q <= D;
end

endmodule
