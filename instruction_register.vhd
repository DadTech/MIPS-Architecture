library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity instruction_register is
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
end instruction_register;

architecture behv of instruction_register is
begin
	process (clk)
	begin
		if (clk'EVENT AND clk = '1') THEN
			if (irWrite = '1') THEN
				out250 <= input(25 downto 0);
				ctrl_sel <= input(31 downto 26);
				read_reg1 <= input(25 downto 21);
				read_reg2 <= input(20 downto 16);
				write_reg <= input(15 downto 11);
				alu_shift <= input(10 downto 6);
				alu_ctrl <= input (5 downto 0);
				out150 <= input(15 downto 0);
			end if;
		end if;
	end process;
end behv;