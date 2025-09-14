library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

ENTITY mux2to1 IS
	generic (WIDTH : positive := 32);
	PORT (d0 : IN STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0);
			d1 : IN STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0);
				s : IN STD_LOGIC;
				y : OUT STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0));
END mux2to1;

ARCHITECTURE behv of mux2to1 IS
BEGIN
	y <= d0 WHEN s='0' ELSE
		  d1;
END behv;