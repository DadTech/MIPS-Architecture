library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity register_en is
	generic (WIDTH : positive := 32);
	port (
		clk : in std_logic;
		input : in std_logic_vector (WIDTH-1 DOWNTO 0);
		en : in std_logic;
		output : out std_logic_vector (WIDTH-1 DOWNTO 0));
end register_en;

architecture behv of register_en is
SIGNAL out_temp : std_logic_vector (WIDTH-1 DOWNTO 0) := x"00000000";
begin
	process(clk)
	begin
		if (clk'EVENT AND clk = '1') then
			if (en = '1') then
				out_temp <= input;
			end if;
		end if;
	end process;
	output <= out_temp;
end behv;