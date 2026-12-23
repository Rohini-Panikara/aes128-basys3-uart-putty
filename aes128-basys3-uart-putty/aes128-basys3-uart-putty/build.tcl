# Creates the Vivado project for the Basys 3 and builds the bitstream.
# Run from this folder:  vivado -mode batch -source build.tcl

set proj_dir ./vivado
create_project aes128_basys3 $proj_dir -part xc7a35tcpg236-1 -force

add_files [glob ./rtl/aes/*.v ./rtl/board/*.v]
add_files -fileset constrs_1 ./constraints/CONSTRAINT_FILE.xdc
add_files -fileset sim_1 ./sim/tb_aes_uart_top.v

set_property top aes_uart_top [current_fileset]
set_property top tb_aes_uart_top [get_filesets sim_1]
update_compile_order -fileset sources_1

launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1

puts "Bitstream: $proj_dir/aes128_basys3.runs/impl_1/aes_uart_top.bit"
