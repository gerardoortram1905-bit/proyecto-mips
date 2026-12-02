# Simulación en ModelSim de tb_tipoR_J
# Uso: en la ventana Transcript de ModelSim escribe
#   cd C:/ruta/a/proyecto-mips
#   do sim/run_tipoR_J.do
# (las rutas de los archivos .mem son relativas a la carpeta del repositorio)

vlib work
vlog src/PC.v src/Sumador.v src/MemInstrucciones.v src/BancoRegistros.v src/alu.v \
     src/ALUControl.v src/UnidadControl.v src/Mux2a1.v src/Concatenador.v \
     src/sign_extend.v src/zero_extend.v src/ShiftLeft2.v src/MemDatos.v src/Datapath.v \
     tb/tb_tipoR_J.v
vsim -onfinish stop -voptargs=+acc work.tb_tipoR_J

add wave -divider "Reloj y PC"
add wave sim:/tb_tipoR_J/clk
add wave -radix unsigned     sim:/tb_tipoR_J/dut/pc
add wave -radix hexadecimal  sim:/tb_tipoR_J/dut/instr
add wave -radix unsigned     sim:/tb_tipoR_J/dut/pc_next
add wave -divider "Campos de la instruccion"
add wave -radix binary   sim:/tb_tipoR_J/dut/opcode
add wave -radix unsigned sim:/tb_tipoR_J/dut/rs
add wave -radix unsigned sim:/tb_tipoR_J/dut/rt
add wave -radix unsigned sim:/tb_tipoR_J/dut/rd
add wave -radix binary   sim:/tb_tipoR_J/dut/funct
add wave -radix decimal  sim:/tb_tipoR_J/dut/imm
add wave -divider "Senales de control"
add wave sim:/tb_tipoR_J/dut/RegDst
add wave sim:/tb_tipoR_J/dut/ALUSrc
add wave sim:/tb_tipoR_J/dut/MemtoReg
add wave sim:/tb_tipoR_J/dut/RegWrite
add wave sim:/tb_tipoR_J/dut/MemRead
add wave sim:/tb_tipoR_J/dut/MemWrite
add wave sim:/tb_tipoR_J/dut/Branch
add wave sim:/tb_tipoR_J/dut/Jump
add wave sim:/tb_tipoR_J/dut/ExtOp
add wave -radix binary sim:/tb_tipoR_J/dut/ALUOp
add wave -radix binary sim:/tb_tipoR_J/dut/alu_control
add wave -divider "Datos"
add wave -radix decimal  sim:/tb_tipoR_J/dut/read_data1
add wave -radix decimal  sim:/tb_tipoR_J/dut/read_data2
add wave -radix decimal  sim:/tb_tipoR_J/dut/imm_ext
add wave -radix decimal  sim:/tb_tipoR_J/dut/alu_b
add wave -radix decimal  sim:/tb_tipoR_J/dut/alu_result
add wave sim:/tb_tipoR_J/dut/zero
add wave -radix decimal  sim:/tb_tipoR_J/dut/mem_read_data
add wave -radix unsigned sim:/tb_tipoR_J/dut/write_reg
add wave -radix decimal  sim:/tb_tipoR_J/dut/write_data
add wave -divider "Siguiente PC"
add wave -radix unsigned sim:/tb_tipoR_J/dut/branch_target
add wave sim:/tb_tipoR_J/dut/PCSrc
add wave -radix unsigned sim:/tb_tipoR_J/dut/jump_address

run -all
wave zoom full
