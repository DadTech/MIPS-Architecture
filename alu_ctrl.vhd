library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity alu_ctrl is
	port (
		ir_rtype : in std_logic_vector (5 DOWNTO 0);
		ir_opcode : in std_logic_vector (5 DOWNTO 0);
		OPsel : out std_logic_vector (4 DOWNTO 0);
		ALUop : in std_logic_vector (1 DOWNTO 0);
		HI_en : out std_logic;
		LO_en : out std_logic;
		ALU_LO_HI : out std_logic_vector (1 DOWNTO 0));
end alu_ctrl;

architecture behv of alu_ctrl is
begin
	process (ALUop)
	begin
		IF ALUOp = "00" THEN
			LO_en <= '0';
			HI_en <= '0';
			ALU_LO_HI <= "00";
			OPsel <= "00000";
		ELSIF ALUOp = "10" then
			ALU_LO_HI <= "00";
			CASE ir_rtype IS
				WHEN "100001" =>
					OPsel <= "00000";
				WHEN "100011" =>
					OPsel <= "00001";
				WHEN "011000" =>
					OPsel <= "00011";
					LO_en <= '1';
					HI_en <= '1';
				WHEN "011001" =>
					OPsel <= "00010";
					LO_en <= '1';
					HI_en <= '1';
				WHEN "100100" =>
					OPsel <= "00100";
				WHEN "100101" =>
					OPsel <= "00101";
				WHEN "100110" =>
					OPsel <= "00110";
				WHEN "000010" =>
					OPsel <= "01000";
				WHEN "000000" =>
					OPsel <= "01001";
				WHEN "000011" =>
					OPSel <= "01010";
				WHEN "101010" =>
					OPSel <= "01011";
				WHEN "101011" =>
					OPSel <= "01110";
				WHEN "010000" =>
					OPsel <= "11111";
					ALU_LO_HI <= "10";
				WHEN "010010" =>
					OPsel <= "11111";
					ALU_LO_HI <= "01";
				WHEN "001000" =>
					OPSel <= "01111";
				WHEN OTHERS =>
			END CASE;
		ELSE 
			ALU_LO_HI <= "00";
			CASE ir_opcode IS
				WHEN "001001" => OPsel <= "00000";
				WHEN "010000" => OPsel <= "00001";
				WHEN "001100" => OPsel <= "00100";
				WHEN "001101" => OPsel <= "00101";
				WHEN "001110" => OPsel <= "00110";
				WHEN "001010" => OPsel <= "01011";
				WHEN "001011" => OPsel <= "01110";
				WHEN "000100" => OPsel <= "10000";
				WHEN "000101" => OPsel <= "10001";
				WHEN "000110" => OPsel <= "10010";
				WHEN "000111" => OPsel <= "01101";
				WHEN "000001" => OPsel <= "10010";
				WHEN OTHERS =>
			END CASE;
		END IF;
	END PROCESS;
end behv;