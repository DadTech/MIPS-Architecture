library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity sign_extender_16 is
	port (
		input : in std_logic_vector (15 downto 0);
		isSigned : in std_logic;
		output : out std_logic_vector (31 downto 0));
end sign_extender_16;

architecture behv of sign_extender_16 is
begin
	output <= std_logic_vector(resize(unsigned(input), 32)) WHEN isSigned = '0' ELSE
					std_logic_vector(resize(signed(input), 32));
end behv;