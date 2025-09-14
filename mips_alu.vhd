library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mips_alu is
generic (WIDTH : positive := 32);
port (
	alu_a : in std_logic_vector(WIDTH-1 DOWNTO 0);
	alu_b : in std_logic_vector(WIDTH-1 DOWNTO 0);
	sel : in std_logic_vector(4 downto 0);
	output : out std_logic_vector(WIDTH-1 downto 0);
	output_high : out std_logic_vector(WIDTH-1 downto 0);
	branch_take : out std_logic;
	IR : in std_logic_vector(4 DOWNTO 0));
end mips_alu;

architecture behv of mips_alu is
SIGNAL z_append : std_logic_vector(WIDTH-1 DOWNTO 0) := (others => '0');
SIGNAL ones_append : std_logic_vector(WIDTH-1 DOWNTO 0) := (others => '1');
BEGIN
	PROCESS(sel, alu_a, alu_b)
	variable tempout_sign : signed (WIDTH*2-1 DOWNTO 0);
	variable tempout_unsign : unsigned (WIDTH*2-1 DOWNTO 0);
	variable temp_sign : signed (WIDTH*2-1 DOWNTO 0);
	variable temp_unsign : unsigned (WIDTH*2-1 DOWNTO 0);
	variable shift : signed (WIDTH*2-1 DOWNTO 0);
	variable compare : boolean;
	BEGIN
		case sel is
		WHEN "00000" =>
			tempout_unsign := unsigned(z_append & alu_a) + unsigned(z_append & alu_b);
			output <= std_logic_vector(tempout_unsign(WIDTH-1 DOWNTO 0));
			output_high <= std_logic_vector(tempout_unsign(WIDTH*2-1 DOWNTO WIDTH));
		WHEN "00001" =>
			tempout_unsign := unsigned(z_append & alu_a) - unsigned(z_append & alu_b);
			output <= std_logic_vector(tempout_unsign(WIDTH-1 DOWNTO 0));
			output_high <= std_logic_vector(tempout_unsign(WIDTH*2-1 DOWNTO WIDTH));
		WHEN "00010" =>
			tempout_unsign := unsigned(alu_a) * unsigned(alu_b);
			output <= std_logic_vector(tempout_unsign(WIDTH-1 DOWNTO 0));
			output_high <= std_logic_vector(tempout_unsign(WIDTH*2-1 DOWNTO WIDTH));
		WHEN "00011" =>
			tempout_sign := signed(alu_a) * signed(alu_b);
			output <= std_logic_vector(tempout_sign(WIDTH-1 DOWNTO 0));
			output_high <= std_logic_vector(tempout_sign(WIDTH*2-1 DOWNTO WIDTH));
		WHEN "00100" =>
			output <= alu_a and alu_b;
			output_high <= z_append;
		WHEN "00101" =>
			output <= alu_a or alu_b;
			output_high <= z_append;
		WHEN "00110" =>
			output <= alu_a xor alu_b;
			output_high <= z_append;
		WHEN "00111" =>
			output <= alu_a xor alu_b;
			output_high <= z_append;
		WHEN "01000" =>
			temp_unsign := unsigned(z_append) & unsigned(alu_a);
			temp_unsign := shift_right(unsigned(temp_unsign), to_integer(unsigned(IR)));
			output <= std_logic_vector(temp_unsign(WIDTH-1 DOWNTO 0));
			output_high <= std_logic_vector(temp_unsign(WIDTH*2-1 DOWNTO WIDTH));
		WHEN "01001" =>
			temp_unsign := unsigned(z_append) & unsigned(alu_a);
			temp_unsign := shift_left(unsigned(temp_unsign), to_integer(unsigned(IR)));
			output <= std_logic_vector(temp_unsign(WIDTH-1 DOWNTO 0));
			output_high <= std_logic_vector(temp_unsign(WIDTH*2-1 DOWNTO WIDTH));
		when "01010" =>
			if (alu_a(WIDTH-1) = '1') THEN 
				temp_sign := signed(ones_append) & signed(alu_a);
			else 
				temp_sign := signed(z_append) & signed(alu_a);
			end if;
			temp_sign := shift_right(temp_sign, to_integer(unsigned(IR)));
			output <= std_logic_vector(temp_sign(WIDTH-1 DOWNTO 0));
			output_high <= std_logic_vector(temp_sign(WIDTH*2-1 DOWNTO WIDTH));
		WHEN "01011" =>
			compare := signed(alu_a) < signed(alu_b);
			if compare then
				output <= std_logic_vector(unsigned(z_append) + 1);
			else 
				output <= z_append;
			end if;
			output_high <= z_append;
		WHEN "01100" =>
			if signed(alu_a) < signed(z_append) then
				branch_take <= '1';
			else 
				branch_take <= '0';
			end if;
				output <= z_append;
				output_high <= z_append;
		WHEN "01101" =>
			if signed(alu_a) > signed(z_append) then
				branch_take <= '1';
			else 
				branch_take <= '0';
			end if;
				output <= z_append;
				output_high <= z_append;
		WHEN "01110" =>
			compare := unsigned(alu_a) < unsigned(alu_b);
			if compare then
				output <= std_logic_vector(unsigned(z_append) + 1);
			else 
				output <= z_append;
			end if;
			output_high <= z_append;
		WHEN "01111" =>
			output <= alu_b;
			output_high <= z_append;
		WHEN "10000" =>
			if signed(alu_a) = signed(alu_b) then
				branch_take <= '1';
			else
				branch_take <= '0';
			end if;
		WHEN "10001" =>
			if not(signed(alu_a) = signed(alu_b)) then
				branch_take <= '1';
			else
				branch_take <= '0';
			end if;
		when "10010" =>
			if signed(alu_a) <= signed(z_append) then
				branch_take <= '1';
			else
				branch_take <= '0';
			end if;
		when "10011" =>
			if signed(alu_a) >= signed(z_append) then
				branch_take <= '1';
			else
				branch_take <= '0';
			end if;
		when others =>
		end case;
	end process;
end behv;
			