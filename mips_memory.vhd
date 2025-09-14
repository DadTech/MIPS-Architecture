library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mips_memory is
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
end mips_memory;

architecture behv of mips_memory is
component RAM2
	PORT
	(
		address		: IN STD_LOGIC_VECTOR (7 DOWNTO 0);
		clock		: IN STD_LOGIC  := '1';
		data		: IN STD_LOGIC_VECTOR (31 DOWNTO 0);
		rden		: IN STD_LOGIC  := '1';
		wren		: IN STD_LOGIC ;
		q		: OUT STD_LOGIC_VECTOR (31 DOWNTO 0)
	);
end component;
SIGNAL ramAddr : std_logic_vector(7 DOWNTO 0);
SIGNAL In0 : std_logic_vector(WIDTH-1 DOWNTO 0);
SIGNAL In1 : std_logic_vector(WIDTH-1 DOWNTO 0);
SIGNAL Out1 : std_logic_vector(WIDTH-1 DOWNTO 0);
SIGNAL Out2 : std_logic_vector(WIDTH-1 DOWNTO 0);
BEGIN
	ramAddr <= baddr(9 downto 2);
	PROCESS(clk)
	BEGIN
		IF (clk'EVENT AND clk = '1') THEN
			IF (baddr = x"0000FFF8" AND memRead = '1') THEN
				dataOut <= In0;
			ELSIF (baddr = x"0000FFFC" AND memRead = '1') THEN
				dataOut <= In1;
			ELSIF (baddr = x"0000FFFC" AND memWrite = '1') THEN
				Out1 <= data_in;
			ELSE
				dataOut <= Out2;
			END IF;
		end if;
	end process;
	
	PROCESS(InPort0, InPort1, InPort0_en, InPort1_en)
	BEGIN
		IF (InPort0_en = '1') THEN
			In0 <= InPort0;
		END IF;
		IF (InPort1_en = '1') THEN
			In1 <= InPort1;
		END IF;
	END PROCESS;
	
	RAM_MEM : RAM2 port map (ramAddr, clk, data_in, memRead, memWrite, Out2);
	OutPort <= Out1;
end behv;