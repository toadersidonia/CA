----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.04.2025 02:21:07
-- Design Name: 
-- Module Name: dataMemory - Behavioral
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

entity dataMemory is
 Port ( clk: in std_logic;
        enable: in std_logic;
        ALURes: in std_logic_vector(31 downto 0); 
        RD2: in std_logic_vector(31 downto 0);
        MemWrite: in std_logic;
        MemData: out std_logic_vector(31 downto 0);
        AluResOut: out std_logic_vector(31 downto 0)   );
end dataMemory;

architecture Behavioral of dataMemory is
type ramMem is array(0 to 63) of std_logic_vector(31 downto 0); 
signal mem: ramMem := (
    x"00000001", --1
    x"80000002", -- -2
    x"00000003", -- 3
    x"00000004", -- 4 => suma (o vedem pe rd2 la final) = 1 + 4 = 5
--    x"00000005",
--    x"00000006",
--    x"00000007",
--    x"00000008",
--    x"00000009",
--    x"0000000a",
    others => x"00000000"
);

signal addr: std_logic_vector(4 downto 0) := (others => '0');

begin


addr <= ALURes(6 downto 2); --impartim la 4 pentru a obtine index ul din memorie
--in vhdl memoria RAM e vazuta ca o matrice de vectori, fiecare element e un vector de 32 de biti
--mem(0) e un cuvand pe 4 bytes, mem(1) e alt cuvant, iar fiecare index acceseaza alt cuvant
--de ex avem adresa 0x000100, IMPARTIM LA 4 SI OBTINEM INDEX UL 1
--avem adresa 0x001000, IMPARTIM LA 4 SI OBTINEM INDEX UL 2
--in codul masina am numere puse la adrese din 4 in 4 (4 octeti fiecare val)

    process(clk)
    begin
        if rising_edge(clk) then
            if MemWrite = '1' and enable = '1' then
                mem(conv_integer(addr)) <= RD2;
            end if;
        end if;
    end process;

    MemData <= mem(conv_integer(addr));
    ALUResOut <= ALURes;

end Behavioral;
