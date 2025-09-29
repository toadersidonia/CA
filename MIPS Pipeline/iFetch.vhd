----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.04.2025 02:21:07
-- Design Name: 
-- Module Name: iFetch - Behavioral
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

entity iFetch is
    Port (clk : in std_logic;
          rst : in std_logic;
          en : in std_logic;
          branchAddr : in std_logic_vector(31 downto 0);
          jumpAddr : in std_logic_vector(31 downto 0);
          jump : in std_logic;
          PCSrc : in std_logic;
          instruction : out std_logic_vector(31 downto 0);
          PCplus4 : out std_logic_vector(31 downto 0));
end iFetch;

architecture Behavioral of iFetch is

--Codul de mai jos realizeaza suma numerelor din memorie care sunt puteri ale lui 2 (verifica si cazul in care numarul e negativ,
--deoarece din prima nu se indeplineste conditia de a fi putere a lui 2)

--Pentru a fi putere a lui 2, numarul trebuie sa indeplineasca conditia: nr & (nr - 1) = 0
--Exemplu: nr = 10000(2) = 16(10)
-- nr - 1 = 01111 => 10000 & 01111 = 00000 => 16 este putere a lui 2

type memROM is array (0 to 31) of std_logic_vector(31 downto 0);
signal romMemory : memROM := (
    b"001000_00000_00100_0000000000000100", --0x20040004 -- 0. addi $4, $0, 4 --numarul de iteratii
    b"000000_00000_00000_00001_00000_100000",  -- 0x00000820  -- 1. add $1, $0, $0 --contorul buclei
    b"000000_00000_00000_00010_00000_100000",  -- 0x00010020  -- 2. add $2, $0, $0 --indexul pentru elementele din memorie
    b"000000_00000_00000_00101_00000_100000",  -- 0x00002820 -- 3. add $5, $0, $0 --retine suma
    b"001000_00000_01001_0000000000000001",  -- 0x20090001 -- 4. addi $9, $0, 1 --pentru scaderea cu 1
    b"000100_00100_00001_0000000000011001",  -- 0x10810019  -- 5. beq $4, $1, 25 --sare in afara buclei daca contorul $1 a ajuns la numarul maxim de iteratii.  !!!!!18
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020 -- 6. add $0, $0, $0 -- no operation
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 7. add $0, $0, $0 -- no operation
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 8. add $0, $0, $0 -- no operation
    b"100011_00010_00011_0000000000000000",  -- 0x8C430000  -- 9. lw $3, 0($2) --incarca numarul din memorie in registru
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020 -- 10. add $0, $0, $0 -- no operation
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 11. add $0, $0, $0 -- no operation
    b"000001_00011_00000_0000000000001110",  -- 0x0460000E  -- 12. blez $3, 14  --daca e negativ sare sa faca urmatoarea iteratie !!!!!7
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 13. add $0, $0, $0 -- no operation
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 14. add $0, $0, $0 -- no operation
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 15. add $0, $0, $0 -- no operation
    b"000000_00011_01001_00110_00000_100010",  -- 0x00693022  -- 16. sub $6, $3, $9 --scade din numarul nostru 1
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020 -- 17. add $0, $0, $0 -- no operation
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 18. add $0, $0, $0 -- no operation
    b"000000_00011_00110_00111_00000_100100", -- 0x00663824 -- 19. and $7, $3, $6  -- nr & (nr - 1) (daca e 0 inseamna ca nr e putere a lui 2)
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020 -- 20. add $0, $0, $0 -- no operation
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 21. add $0, $0, $0 -- no operation
    b"000101_00111_00000_0000000000000100",  -- 0x14E80004  --22. bne $7, $0, 4 --daca nr & (nr - 1) != 0 nu e putere a lui 2 si sare la urmatoarea iteratie
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020 -- 23. add $0, $0, $0 -- no operation
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 24. add $0, $0, $0 -- no operation
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 25. add $0, $0, $0 -- no operation
    b"000000_00101_00011_00101_00000_100000",  -- 0x00A32820  -- 26. add $5, $5, $3 --in caz contrar, il adauga la suma
    b"001000_00001_00001_0000000000000001",  -- 0x20210001  -- 27. addi $1, $1, 1 --crestem numarul de iteratii
    b"001000_00010_00010_0000000000000100", -- 0x20420004 -- 28. addi $2, $2, 4  --crestem indexul pentru a merge pe urmatoarea pozitie din memorie
    b"000010_00000000000000000000000101",  -- 0x08000005  -- 29. j 5 --sarim din nou la instructiunea beq pentru a continua bucla
    b"000000_00000_00000_00000_00000_100000",  -- 0x00000020  -- 30. add $0, $0, $0 -- no operation
    b"101011_00000_00101_0000000000000000",  -- 0xAC050000  --31. sw $5, 0($0)
    others => b"00000000000000000000000000000000" );                
    
signal PC : std_logic_vector(31 downto 0) := (others => '0');
signal PCAux, nextPC, mux1out: std_logic_vector(31 downto 0);

begin

    process(clk, rst)
    begin
        if rst = '1' then
            PC <= (others => '0');
        elsif rising_edge(clk) then
            if en = '1' then
                PC <= nextPC;
            end if;
        end if;
    end process;

    instruction <= romMemory(conv_integer(PC(6 downto 2)));

    PCAux <= PC + 4;
    PCplus4 <= PCAux;

    mux1out <= branchAddr when PCSrc = '1' else PCAux;  
    
    nextPC <= jumpAddr when jump = '1' else mux1out; 
    
end Behavioral;