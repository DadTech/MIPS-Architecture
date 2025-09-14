--MARC PERLAS
--12704

LIBRARY ieee ;
USE ieee.std_logic_1164.all ;

ENTITY mux4to1 IS
	generic (WIDTH : positive := 32);
	PORT (d0, d1, d2, d3 : IN STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0);
				s : IN STD_LOGIC_VECTOR (1 DOWNTO 0);
				y : OUT STD_LOGIC_VECTOR (WIDTH-1 DOWNTO 0));
END mux4to1;

ARCHITECTURE behv of mux4to1 IS
BEGIN
	y <= d0 WHEN s="00" ELSE
		  d1 WHEN s="01" ELSE
		  d2 WHEN s="10" ELSE
		  d3;
END behv;