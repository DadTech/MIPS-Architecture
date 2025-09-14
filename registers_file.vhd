library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity registers_file is
	generic (WIDTH : positive := 32);
	port (
		clk : in std_logic;
		read_reg1 : in std_logic_vector (4 DOWNTO 0);
		read_reg2 : in std_logic_vector (4 DOWNTO 0);
		write_reg : in std_logic_vector (4 DOWNTO 0);
		regWrite : in std_logic;
		jal : in std_logic;
		write_data : in std_logic_vector (WIDTH-1 DOWNTO 0);
		read_data1 : out std_logic_vector (WIDTH-1 DOWNTO 0);
		read_data2 : out std_logic_vector (WIDTH-1 DOWNTO 0));
end registers_file;

architecture behv of registers_file is
begin
	process (clk)
	begin
		if (clk'EVENT AND clk = '1') THEN
			read_data1 <= x"11110000";
			read_data2 <= x"00001111";
		end if;
	end process;
end behv;