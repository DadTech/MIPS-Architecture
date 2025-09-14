library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mips_ctrl is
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
end mips_ctrl;

architecture behv of mips_ctrl is
SIGNAL state : std_logic_vector (4 DOWNTO 0) := "00000";
SIGNAL opcode : std_logic_vector (5 downto 0);
SIGNAL delay : std_logic_vector (3 downto 0) := "0000";
begin
	process(clk)
	BEGIN
		IF (clk'EVENT AND clk = '1') THEN
			--prepare, add 4 to the PC	
			IF (state = "00000") THEN
			MemRead <= '1';
			MemWrite <= '0';
			RegWrite <= '0';
			IsSigned <= '0';
			delay <= std_logic_vector(unsigned(delay) + 1);
				IF (delay = "0011") THEN
					IRWrite <= '1';
					IorD  <= '0';
				ELSIF (delay = "0100") THEN
					state <= "00001";
					delay <= "0000";
				END IF;
			ELSIF (state = "00001") THEN
				IsSigned <= '0';
				MemRead <= '1';
				MemWrite <= '0';
				AluSrcA <= '0';
				IRWrite <= '1';
				IorD  <= '0';
				AluSrcB <= "01";
				ALUOp <= "00";
				PCWrite <= '1';
				PCSource <= "00";
				RegWrite <= '0';
				state <= "00010";

			--decode step
			ELSIF (state = "00010") THEN
				PCWrite <= '0';
				MemRead <= '0';
				state <= "00011";
			ELSIF (state = "00011") THEN
			opcode <= ir;
			delay <= std_logic_vector(unsigned(delay) + 1);
				IF (delay = "0110") THEN
					IRWrite <= '0';
					IorD  <= '0';
					delay <= "0000";
					CASE opcode is
						when "000000" => state <= "01010";
						when "001001" => state <= "01010";
						when "010000" => state <= "01010";
						when "001100" => state <= "01010";
						when "001101" => state <= "01010";
						when "001110" => state <= "01010";
						when "001010" => state <= "01010";
						when "001011" => state <= "01010";
						
						when "100011" => state <= "00100";
						when "101011" => state <= "00100";
						
						when "000010" => state <= "01100";
						when "000011" => state <= "01100";
						
						when "000100" => state <= "01101";
						when "000101" => state <= "01101";
						when "000110" => state <= "01101";
						when "000111" => state <= "01101";
						when "000001" => state <= "01101";
						when others =>
					end case;
				end if;
			ELSIF (state = "00100") THEN
				AluSrcA <= '1';
				AluSrcB <= "10";
				ALUOp <= "00";
				state <= "00101";
			ELSIF (state = "00101") THEN
				CASE opcode is
					when "100011" => state <= "00110";
					when "101011" => state <= "01000";
					when others =>
				end case;
			--lw1
			ELSIF (state = "00110") THEN
				MemRead <= '1';
				MemWrite <= '0';
				IorD <= '1';
				state <= "00111";
			ELSIF (state = "00111") THEN
				state <= "01001";
			--sw
			ELSIF (state = "01000") THEN
				MemRead <= '0';
				MemWrite <= '1';
				IorD <= '1';
				state <= "11111";
			--lw2
			ELSIF (state = "01001") THEN
				RegDst <= '0';
				RegWrite <= '1';
				MemToReg <= '1';
				delay <= std_logic_vector(unsigned(delay) + 1);
				if (delay = "0100") THEN
					state <= "11111";
					delay <= "0000";
				end if;
			-- r type or i type
			ELSIF (state = "01010") THEN
				ALUSrcA <= '1';
				IF opcode = "000000" THEN
					ALUSrcB <= "00";
					ALUOp <= "10";
				ELSE 
					ALUSrcB <= "10";
					ALUOp <= "11";
					IsSigned <= '1'; 
				END IF;
				delay <= std_logic_vector(unsigned(delay) + 1);
				if (delay = "0010") THEN
					state <= "01011";
					delay <= "0000";
				end if;
			ELSIF (state = "01011") THEN
				RegWrite <= '1';
				MemToReg <= '0';
				IF opcode = "000000" THEN
					RegDst <= '1';
				ELSE
					RegDst <= '0';
				END IF;
				delay <= std_logic_vector(unsigned(delay) + 1);
				if (delay = "0100") THEN
					state <= "11111";
					delay <= "0000";
				end if;
				state <= "11111";
			--jump
			ELSIF (state = "01100") THEN
				IF opcode = "000011" THEN
					RegWrite <= '1';
					MemToReg <= '0';
				END IF;
				PCWrite <= '1';
				PCSource <= "10";
				delay <= std_logic_vector(unsigned(delay) + 1);
				if (delay = "0100") THEN
					state <= "11111";
					delay <= "0000";
				end if;
			--branch
			ELSIF (state = "01101") THEN
				ALUSrcA <= '1';
				ALUSrcB <= "00";
				ALUOp <= "01";
				PCWriteCond <= '1';
				PcSource <= "01";
				state <= "11111";
			ELSIF (state = "11111") THEN
				state <= "00001";
			END IF;
		END IF;
	END PROCESS;
END behv;