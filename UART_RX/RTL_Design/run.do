# QuestaSim / ModelSim script for the UART receiver.
# Can be launched from any working directory:
#   do /path/to/UART_Project/UART_RX/RTL_Design/run.do

set script_dir [file dirname [file normalize [info script]]]
cd $script_dir

if {![file exists work]} {
    vlib work
}
vmap work [file join $script_dir work]

vlog -sv \
    UART_RX.v \
    FSM.v \
    data_samling.v \
    deserializer.v \
    edge_bit_counter.v \
    parity_check.v \
    start_check.v \
    stop_check.v \
    ../TestBench/UART_RX_tb.sv

vsim -voptargs=+acc work.UART_RX_tb
do wave.do
run -all
