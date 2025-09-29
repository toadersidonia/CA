----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06.04.2025 18:09:43
-- Design Name: 
-- Module Name: unitControl - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity unitControl is
  Port ( opcode: in std_logic_vector(5 downto 0); 
         clk: in std_logic;
         regDst: out std_logic;
         extOp: out std_logic;
         ALUSrc: out std_logic;
         branch: out std_logic;
         jump: out std_logic;
         ALUOp: out std_logic_vector(1 downto 0);
         memWrite: out std_logic;
         memtoReg: out std_logic;
         regWrite: out std_logic;
         branchLez: out std_logic;
         branchNe: out std_logic);
end unitControl;

architecture Behavioral of unitControl is

begin
    
    process(clk, opcode)
    begin
    regDst <= '0';
    extOp <= '0';
    ALUSrc <= '0';
    branch <= '0';
    jump <= '0';
    ALUOp <= "00";
    memWrite <= '0';
    memtoReg <= '0';
    regWrite <= '0';
    branchLez <= '0';
    branchNe <= '0';
        case opcode is
            when "000000" => regDst <= '1';  
                            ALUOp <= "00";
                            regWrite <= '1'; --tip R
            when "001000" => regWrite <= '1'; 
                            ALUSrc <= '1';
                            extOp <= '1'; --addi
                             ALUOp <= "01";
            when "000100" => extOp <= '1';
                            branch <= '1';
                            ALUOp <= "10"; --beq
            when "100011" => extOp <= '1';
                            ALUSrc <= '1';
                            memtoReg <= '1';
                            regWrite <= '1'; --lw
                            ALUOp <= "01";
            when "000001" => extOp <= '1';
                            ALUOp <= "10"; --blez  --10 la toate ca se face scadere
                            branchLez <= '1';
            when "000101" => extOp <= '1';
                            ALUOp <= "10"; 
                            branchNe <= '1';--bne
            when "101011" => regDst <= '0';
                            extOp <= '1';
                            ALUSrc <= '1'; 
                            ALUOp <= "01";
                            memWrite <= '1';
                            memtoReg <= '0'; --sw
            when "000010" => jump <= '1';
            when others =>  null;
        end case;
    end process;
end Behavioral;
