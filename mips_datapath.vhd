library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity mips_datapath is
	generic (WIDTH : positive := 32);
	port (
		pcwritecond, pcwrite, IorD, MemRead, MemWrite, MemToReg, IRWrite : in std_logic;
		JumpAndLink, isSigned : in std_logic;
		ALUSrcA, RegWrite, RegDst : in std_logic;
		ALUOp : in std_logic_vector (1 DOWNTO 0);
		ALUSrcB : in std_logic_vector (1 DOWNTO 0);
		PCSource : in std_logic_vector (1 DOWNTO 0);
		InPort0 : in std_logic_vector (9 DOWNTO 0);
		InPort1 : in std_logic_vector (9 DOWNTO 0);
		InPort0_en : in std_logic;
		InPort1_en : in std_logic;
		clk : in std_logic;
		OutPort : out std_logic_vector (WIDTH-1 DOWNTO 0);
		ctrl_sel : out std_logic_vector (5 DOWNTO 0);
		rst : in std_logic);
end mips_datapath;


architecture behv of mips_datapath is
component mips_alu
generic (WIDTH : positive := 32);
port (
	alu_a : in std_logic_vector(WIDTH-1 DOWNTO 0);
	alu_b : in std_logic_vector(WIDTH-1 DOWNTO 0);
	sel : in std_logic_vector(4 downto 0);
	output : out std_logic_vector(WIDTH-1 downto 0);
	output_high : out std_logic_vector(WIDTH-1 downto 0);
	branch_take : out std_logic;
	IR : in std_logic_vector(4 DOWNTO 0));
end component;

component alu_ctrl
port (
		ir_rtype : in std_logic_vector (5 DOWNTO 0);
		ir_opcode : in std_logic_vector (5 DOWNTO 0);
		OPsel : out std_logic_vector (4 DOWNTO 0);
		ALUop : in std_logic_vector (1 DOWNTO 0);
		HI_en : out std_logic;
		LO_en : out std_logic;
		ALU_LO_HI : out std_logic_vector (1 DOWNTO 0));
end component;

component mips_memory
generic (WIDTH : positive := 32);
port (
	baddr : in std_logic_vector(WIDTH-1 DOWNTO 0);
	data_in : in std_logic_vector(WIDTH-1 DOWNTO 0);
	memRead : in std_logic;
	memWrite : in std_logic;
	InPort0 : in std_logic_vector(WIDTH-1 DOWNTO 0);
	InPort0_en : in std_logic;
	InPort1 : in std_logic_vector(WIDTH-1 DOWNTO 0);
	InPort1_en : in std_logic;
	clk : in std_logic;
	OutPort : out std_logic_vector(WIDTH-1 DOWNTO 0);
	dataOut : out std_logic_vector(WIDTH-1 DOWNTO 0));
end component;

component mux4to1
generic (WIDTH : positive := 32);
	PORT (d0, d1, d2, d3 : IN STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0);
				s : IN STD_LOGIC_VECTOR (1 DOWNTO 0);
				y : OUT STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0));
end component;

component mux2to1
	generic (WIDTH : positive := 32);
	PORT (d0 : IN STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0);
			d1 : IN STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0);
				s : IN STD_LOGIC;
				y : OUT STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0));
end component;

component registerfile
	port (
		clk : in std_logic;
        rst : in std_logic;
		  
        rd_addr0 : in std_logic_vector(4 downto 0); --read reg 1
        rd_addr1 : in std_logic_vector(4 downto 0); --read reg 2
		  
        wr_addr : in std_logic_vector(4 downto 0); --write register
        wr_en : in std_logic;
        wr_data : in std_logic_vector(31 downto 0); --write data
		  
        rd_data0 : out std_logic_vector(31 downto 0); --read data 1
        rd_data1 : out std_logic_vector(31 downto 0); --read data 2
		  --JAL
		  PC_4 : in std_logic_vector(31 downto 0);
		  JumpAndLink : in std_logic);
end component;

component register_noen
	generic (WIDTH : positive := 32);
	port (
		clk : in std_logic;
		input : in std_logic_vector (WIDTH-1 DOWNTO 0);
		output : out std_logic_vector (WIDTH-1 DOWNTO 0));
end component;

component register_en
	generic (WIDTH : positive := 32);
	port (
		clk : in std_logic;
		input : in std_logic_vector (WIDTH-1 DOWNTO 0);
		en : in std_logic;
		output : out std_logic_vector (WIDTH-1 DOWNTO 0));
end component;

component instruction_register
	generic (WIDTH : positive := 32);
	port (
		clk : in std_logic;
		input : in std_logic_vector (WIDTH-1 DOWNTO 0);
		irWrite : in std_logic;
		out250 : out std_logic_vector (25 downto 0);
		ctrl_sel : out std_logic_vector (5 downto 0);
		read_reg1 : out std_logic_vector (4 downto 0);
		read_reg2 : out std_logic_vector (4 downto 0);
		write_reg : out std_logic_vector (4 downto 0);
		alu_shift : out std_logic_vector (4 downto 0);
		alu_ctrl : out std_logic_Vector (5 downto 0);
		out150 : out std_logic_vector (15 downto 0));
end component;

component sign_extender_16
	port (
		input : in std_logic_vector (15 downto 0);
		isSigned : in std_logic;
		output : out std_logic_vector (31 downto 0));
end component;

SIGNAL branch_take : std_logic;
SIGNAL write_pc : std_logic;
SIGNAL pc_cur : std_logic_vector (WIDTH-1 DOWNTO 0) := x"00000000";
SIGNAL pc_next : std_logic_vector (WIDTH-1 DOWNTO 0) := x"00000000";
SIGNAL memIn : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL In0 : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL In1 : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL mem_out : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL RegA : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL RegB : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL RegMem : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL pc_imm : std_logic_vector (25 DOWNTO 0);
SIGNAL read1 : std_logic_vector (4 DOWNTO 0);
SIGNAL readData1 : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL readData2 : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL read2 : std_logic_vector (4 downto 0);
signal write1 : std_logic_vector (4 downto 0);
signal aluShift : std_logic_vector (4 DOWNTO 0);
signal IRALU : std_logic_vector(5 downto 0);
SIGNAL ctrlsel : std_logic_vector(5 downto 0);
SIGNAL OpSelect : std_logic_vector(4 downto 0);
SIGNAL out150 : std_logic_vector(15 downto 0);
SIGNAL writeReg : std_logic_vector (4 downto 0);
signal dataWrite : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL aluOutMux : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL ALUA : std_logic_vector (WIDTH-1 DOWNTO 0) := x"00000000";
SIGNAL ALUB : std_logic_vector (WIDTH-1 DOWNTO 0) := x"00000000";
SIGNAL Extend150 : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL Shift150 : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL HiEN: std_logic;
Signal LoEN: std_logic;
SIGNAL aluLoHi : std_logic_vector (1 DOWNTO 0);
SIGNAL outLo_temp : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL outHi_temp : std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL aluOut: std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL outLo: std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL outHi: std_logic_vector (WIDTH-1 DOWNTO 0);
SIGNAL pcConcat : std_logic_vector (WIDTH-1 DOWNTO 0);

signal gnd : std_logic_vector(31 downto 0);

begin
	write_pc <= ((pcwritecond AND branch_take) OR pcwrite);
	In0 <= std_logic_vector(resize(unsigned(InPort0), 32));
	In1 <= std_logic_vector(resize(unsigned(InPort1), 32));
	Shift150 <= std_logic_vector(shift_left(unsigned(Extend150), 2));
	pcConcat <= pc_cur(31 downto 28) & (pc_imm & "00");
	
	Sign_Extender: sign_extender_16 port map (out150, isSigned, Extend150);
	
	PC: register_en port map(clk, pc_next, write_pc, pc_cur);
	
	PC_SEL : mux2to1 port map(pc_cur, aluOut, IorD, memIn);
	
	MEMORY : mips_memory port map(memIn, RegB, 
					MemRead, MemWrite, In0, InPort0_en, 
					In1, InPort1_en, clk, OutPort, mem_out);
					
	Mem_Reg : register_noen port map (clk, mem_out, RegMem);
	
	IR : instruction_register port map (clk, mem_out, IRWrite,
					pc_imm, ctrlsel, read1, read2, write1, aluShift,
					IRALU, out150);
					
	ctrl_sel <= ctrlsel;
	write_mux : mux2to1 generic map (WIDTH => 5)
	port map (read2, write1, RegDst, writeReg);
	
	data_mux : mux2to1 port map (aluOutMux, RegMem, MemToReg, dataWrite);
	
	RF : registerfile port map (clk, rst, read1, read2, writeReg, RegWrite,
					dataWrite, readData1, readData2,
					gnd, JumpAndLink);
					
	RegisterA : register_noen port map (clk, readData1, RegA);
	RegisterB : register_noen port map (clk, readData2, RegB);
	
	muxAluA: mux2to1 port map (pc_cur, RegA, ALUSrcA, ALUA);
	muxAluB: mux4to1 port map (RegB, x"00000004", Extend150, Shift150, AluSrcB, ALUB);
	
	ALU: mips_alu port map (ALUA, ALUB, OpSelect, outLo_temp, outHi_temp, branch_take, aluShift);
	AluCTRL : alu_ctrl port map (IRALU, ctrlsel, OpSelect, ALUOp, HiEN, LoEN, aluLoHi);
	
	ALUOutReg : register_noen port map (clk, outLo_temp, aluOut);
	RegisterLo : register_en port map (clk, outLo_temp, LoEN, outLo);
	RegisterHI : register_en port map (clk, outHi_temp, HiEN, outHi);
	
	aluOutputMux : mux4to1 port map (aluOut, outLo, outHi, x"00000000", aluLoHi, aluOutMux);
	
	MuxPC: mux4to1 port map (outLo_temp, aluOut, pcConcat, x"00000000", PCSource, pc_next);
	
end behv;