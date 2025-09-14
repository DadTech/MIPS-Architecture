library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_level is
	generic (WIDTH : positive := 32);
	port (
		clk    : in  std_logic;
		button : in  std_logic_vector(1 downto 0);
		switch : in  std_logic_vector(9 downto 0);
		led0    : out std_logic_vector(6 downto 0);
    led0_dp : out std_logic;
    led1    : out std_logic_vector(6 downto 0);
    led1_dp : out std_logic;
    led2    : out std_logic_vector(6 downto 0);
    led2_dp : out std_logic;
    led3    : out std_logic_vector(6 downto 0);
    led3_dp : out std_logic;
    led4    : out std_logic_vector(6 downto 0);
    led4_dp : out std_logic;
    led5    : out std_logic_vector(6 downto 0);
    led5_dp : out std_logic);
end top_level;

architecture behv of top_level is
	component mips_datapath
		port (pcwritecond, pcwrite, IorD, MemRead, MemWrite, MemToReg, IRWrite : in std_logic;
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
end component;
	component mips_ctrl
		port (
			ir : in std_logic_vector (5 DOWNTO 0);
		clk : in std_logic;
		PCWriteCond : out std_logic;
		PCWrite : out std_logic;
		IorD : out std_logic;
		MemRead : out std_logic;
		MemWrite : out std_logic;
		MemToReg : out std_logic;
		IRWrite : out std_logic;
		JumpAndLink : out std_logic;
		IsSigned : out std_logic;
		PCSource : out std_logic_vector (1 DOWNTO 0);
		ALUOp : out std_logic_vector (1 DOWNTO 0);
		AluSrcB : out std_logic_vector (1 DOWNTO 0);
		ALUSrcA : out std_logic;
		RegWrite : out std_logic;
		RegDst : out std_logic);
	end component;
	signal ctrl_sel : std_logic_vector (5 downto 0);
	signal PCWriteCond : std_logic;
	signal PCWrite, IorD, MemRead, MemWrite, MemToReg, IRWrite : std_logic;
	signal JumpAndLink, IsSigned, AluSrcA, RegWrite, RegDst : std_logic;
	signal PCSource, ALUOp, AluSrcB : std_logic_vector (1 DOWNTO 0);
	signal output : std_logic_vector (WIDTH-1 DOWNTO 0);
	signal in1 : std_logic_vector (9 downto 0);
	signal in2 : std_logic_vector (9 downto 0);
	signal in1_en : std_logic;
	signal in2_en : std_logic;
	signal rst : std_logic;
begin
	in1 <= '0' & switch(8 downto 0);
	in2 <= '0' & switch(8 downto 0);
	in1_en <= switch(9);
	in2_en <= not switch(9);
	rst <= not button(0);
	datapath: mips_datapath port map (PCWriteCond, PCWrite, IorD, MemRead, MemWrite,
		MemToReg, IRWrite, JumpAndLink, IsSigned, AluSrcA, RegWrite, RegDst,
		ALUOp, AluSrcB, PCSource, in1, in2,
		in1_en, in2_en, clk, output, ctrl_sel, rst);
		
	control : mips_ctrl port map (ctrl_sel, clk, PCWriteCond, PCWrite,
		IorD, MemRead, MemWrite, MemToReg, IRWrite, JumpAndLink, IsSigned, PCSource,
		ALUOp, AluSrcB, AluSrcA, RegWrite, RegDst);
		
end behv;