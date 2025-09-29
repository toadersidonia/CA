----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 14.03.2025 12:50:40
-- Design Name: 
-- Module Name: register_file_lab3 - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity iDecode is 
    Port ( Instr: in std_logic_vector(25 downto 0);
           WriteAddress: in STD_LOGIC_VECTOR(4 downto 0);
           clk: in std_logic; 
           en: in std_logic;
           write_data: in std_logic_vector(31 downto 0);
           register_write: in std_logic;
           read_data1: out std_logic_vector(31 downto 0);
           read_data2: out std_logic_vector(31 downto 0);
           extOp: in std_logic;
           ext_imm: out std_logic_vector(31 downto 0); 
           func: out std_logic_vector(5 downto 0);
           sa: out std_logic_vector(4 downto 0);
           rt: out std_logic_vector(4 downto 0);
           rd: out std_logic_vector(4 downto 0)
           
    );
end iDecode;
 
architecture Behavioral of iDecode is
type reg_array is array(0 to 31) of STD_LOGIC_VECTOR(31 downto 0);
signal reg_file : reg_array := (others => X"00000000");

 
begin
 
    process(clk)			
    begin
        if falling_edge(clk) then
            if en = '1' and register_write = '1' then
                reg_file(conv_integer(WriteAddress)) <= write_data;		
            end if;
        end if;
    end process;		

    read_data1 <= reg_file(conv_integer(Instr(25 downto 21))); -- rs INDEXUL REGISTRULUI ESTE UN NR INTRE 0 SI 31
    read_data2 <= reg_file(conv_integer(Instr(20 downto 16))); -- rt

    Ext_Imm(15 downto 0) <= Instr(15 downto 0); 
    Ext_Imm(31 downto 16) <= (others => Instr(15)) when ExtOp = '1' else (others => '0');   
 
    sa <= Instr(10 downto 6);
    func <= Instr(5 downto 0);
    
    rt <= Instr(20 downto 16);
    rd <= Instr(15 downto 11);
end Behavioral;
