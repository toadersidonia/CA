----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 07.04.2025 13:13:52
-- Design Name: 
-- Module Name: ALU - Behavioral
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
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.numeric_std.ALL;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity ALU is
  Port (
        rd1: in std_logic_vector(31 downto 0);
        rd2: in std_logic_vector(31 downto 0);
        ALUSrc: in std_logic;
        extImm: in std_logic_vector(31 downto 0);
        sa: in std_logic_vector(4 downto 0); 
        func: in std_logic_vector(5 downto 0); 
        ALUOp: in std_logic_vector(1 downto 0);
        index: in std_logic_vector(31 downto 0); 
        branchAddress: out std_logic_vector(31 downto 0);
        zeroDetector: out std_logic;
        lezDetector: out std_logic;
        ALURes: out std_logic_vector(31 downto 0);
        rt: in std_logic_vector(4 downto 0);
        rd: in std_logic_vector(4 downto 0);
        regDst: in std_logic;
        regDestination: out std_logic_vector(4 downto 0));
end ALU;

architecture Behavioral of ALU is
signal ALUCtrl: std_logic_vector(1 downto 0) := (others => '0');
signal iesireMux, ALUResAux: std_logic_vector(31 downto 0) := (others => '0');

begin
--ALU Control
    process(ALUOp, func)
    begin
        case ALUOp is
            when "00" =>  --cand e 00 decidem in functie de function code
                case func is 
                    when "100000" => ALUCtrl <= "00"; --adunare
                    when "100010" => ALUCtrl <= "01"; -- scadere
                    when "100100" => ALUCtrl <= "10"; --and 
                    when others => ALUCtrl <= (others => 'X');  
                end case;
            when "01" => ALUCtrl <= "00"; --adunare
            when "10" => ALUCtrl <= "01"; --scadere
            when others => ALUCtrl <= (others => 'X');           
        end case;
    end process;

    with ALUSrc select
        iesireMux <= rd2 when '0',
                     extImm when '1',
                    (others => '0') when others;
                
    branchAddress <= index + (extImm(29 downto 0) & "00");
    
    with RegDst select
        regDestination <= rt when '0',
                          rd when '1',
                          (others => '0') when others;
    
    process(ALUCtrl, sa, rd1, iesireMux)
    begin
        case ALUCtrl is
            when "00" => ALUResAux <= std_logic_vector(signed(rd1) + signed(iesireMux));
            when "01" => ALUResAux <= std_logic_vector(signed(rd1) - signed(iesireMux));
            when "10" => ALUResAux <= rd1 and iesireMux;
            when others =>  ALUResAux <= (others => '0');
        end case;
    end process;
    
    lezDetector <= '1' when rd1(31) = '1' else '0';
    zeroDetector <= '1' when ALUResAux = 0 else '0';
               
    AluRes <= ALUResAux;

end Behavioral;
