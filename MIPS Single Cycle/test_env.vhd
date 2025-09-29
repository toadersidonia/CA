----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 24.02.2025 13:53:06
-- Design Name: 
-- Module Name: test_env - Behavioral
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

use IEEE.STD_LOGIC_UNSIGNED.ALL; 

entity test_env is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC_VECTOR (4 downto 0);
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           an : out STD_LOGIC_VECTOR (7 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0)
           );
end test_env;

architecture Behavioral of test_env is
 
component MPG is
  Port ( btn: in STD_LOGIC; 
         clk: in STD_LOGIC;
         enable: out STD_LOGIC
  );
end component;
 
component SSD is
  Port ( clk: in std_logic;
         digits: in std_logic_vector(31 downto 0);
         anod: out std_logic_vector(7 downto 0);
         catod: out std_logic_vector(6 downto 0));
end component;
 
component iFetch is
  Port (  clk : in std_logic;
          rst : in std_logic;
          en : in std_logic;
          branchAddr : in std_logic_vector(31 downto 0);
          jumpAddr : in std_logic_vector(31 downto 0);
          jump : in std_logic;
          PCSrc : in std_logic;
          instruction : out std_logic_vector(31 downto 0);
          PCplus4 : out std_logic_vector(31 downto 0));
end component;
 
component iDecode is 
    Port ( Instr: in std_logic_vector(25 downto 0);
           clk: in std_logic; 
           en: in std_logic;
           write_data: in std_logic_vector(31 downto 0);
           register_write: in std_logic;
           read_data1: out std_logic_vector(31 downto 0);
           read_data2: out std_logic_vector(31 downto 0);
           regDst: in std_logic;
           extOp: in std_logic;
           ext_imm: out std_logic_vector(31 downto 0); 
           func: out std_logic_vector(5 downto 0);
           sa: out std_logic_vector(4 downto 0)
    );
end component;
 
component unitControl is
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
end component;
 
component dataMemory is
Port ( clk: in std_logic;
       enable: in std_logic;
        ALURes: in std_logic_vector(31 downto 0); 
        RD2: in std_logic_vector(31 downto 0);
        MemWrite: in std_logic;
        MemData: out std_logic_vector(31 downto 0);
        AluResOut: out std_logic_vector(31 downto 0)   );
end component;
 
component ALU is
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
        lez: out std_logic;
        ALURes: out std_logic_vector(31 downto 0));
end component;
 
signal enable: std_logic := '0';
signal reset: std_logic := '0';
signal instruction: std_logic_vector(31 downto 0) := (others => '0');
signal index: std_logic_vector(31 downto 0) := (others => '0');
signal digits: std_logic_vector(31 downto 0) := (others => '0');
signal sa: std_logic_vector(4 downto 0) := (others => '0');
signal rd2, rd1, wd: std_logic_vector(31 downto 0) := (others => '0');
signal func: std_logic_vector(5 downto 0) := (others => '0');
signal regDst, extOp, regWrite: std_logic;
signal ext_imm: std_logic_vector(31 downto 0) := (others => '0');
signal ALUSrc, PCSrc: std_logic;
signal branch: std_logic;
signal jump: std_logic;
signal ALUOp: std_logic_vector(1 downto 0);
signal memWrite: std_logic;
signal memtoReg: std_logic;
signal sum: std_logic_vector(31 downto 0);
signal sa_ext, func_ext: std_logic_vector(31 downto 0);
signal branchNe, branchLez: std_logic;
signal branchAddr, jumpAddr, ALURes, ALUResOut, memData: std_logic_vector(31 downto 0);
signal zeroDetector, lez: std_logic;
signal indexPlus4: std_logic_vector(31 downto 0);

begin
 
    if_mpg: MPG port map(btn => btn(0), clk => clk, enable => enable);
    ts_rst_mpg: MPG port map(btn => btn(1), clk => clk, enable => reset);
--  instr_fetch: iFetch port map(x"00000000", x"00000010", sw(0), sw(1), enable, instruction, index, clk, reset);
--    instr_fetch: iFetch port map(x"00000000", x"00000010", sw(0), jump, enable, instruction, index, clk, reset);
    instr_fetch: iFetch port map(clk, reset, enable, branchAddr, jumpAddr, jump, PCSrc, instruction, index);
    instr_decode: iDecode port map(Instr => instruction(25 downto 0), clk => clk, en => enable, write_data => wd, register_write => regWrite, read_data1 => rd1, read_data2 => rd2, regDst => regDst, extOp => extOp, ext_imm => ext_imm, func => func, sa => sa);
    uc: unitControl port map(instruction(31 downto 26), clk, regDst, extOp, ALUSrc, branch, jump, ALUOp, memWrite, memtoReg, regWrite, branchLez, branchNe);
    ssd_if: SSD port map(clk, digits, an, cat);
    alu_portmap: ALU port map(rd1, rd2, ALUSrc, ext_imm, sa, func, ALUOp, index, branchAddr, zeroDetector, lez, ALURes);
    memData_pm: dataMemory port map(clk, enable, ALURes, rd2, memWrite, memData, ALUResOut);

   
  --  sum <= rd1 + rd2; --pt idecode
    sa_ext <= x"000000" & "000" & sa;
    func_ext <= x"000000" & "00" & func;
   
   --AFISARE INSTRUCITUNI/PC INSTRUCTION FETCH
--    with sw(7) select
--       digits <= instruction when '0',
--                 index when '1',
--                 (others => 'X') when others;

   --PENTRU INSTRUCTION DECODE 
--    process(clk)
--    begin
--        case sw(7 downto 5) is
--            when "000" => digits <= instruction;
--            when "001" => digits <= index;
--            when "010" => digits <= rd1;
--            when "011" => digits <= rd2;
--            when "100" => digits <= wd;
--            when "101" => digits <= sa_ext;
--            when "110" => digits <= func_ext;
--            when others => digits <= x"00000000";
--        end case;
--    end process;
    
    --pt Execution Unit
    process(clk)
    begin
        case sw(2 downto 0) is
            when "000" => digits <= instruction;
            when "001" => digits <= index;
            when "010" => digits <= rd1;
            when "011" => digits <= rd2;
            when "100" => digits <= ext_imm;
            when "101" => digits <= ALURes;
            when "110" => digits <= memData;
            when "111" => digits <= wd;
            when others => digits <= x"00000000";
        end case;
    end process;
    
    --WRITE BACK
    with memToReg select  
        wd <= AluResOut when '0',
              memData when '1',
              (others => 'X') when others;

PCSrc <= ((branch and zeroDetector) or (not zeroDetector and branchNe) or (lez and branchLez));
jumpAddr <= index(31 downto 28) & instruction(25 downto 0) & "00";
--jumpAddr <= "000000" & instruction(25 downto 0);

    led(11) <= regDst;
    led(10) <= regWrite;
    led(9) <= ALUSrc;
    led(8) <= extOp; 
    led(7 downto 6) <= ALUOp;
    led(5) <= memWrite;
    led(4) <= memToReg;
    led(3) <= branch;
    led(2) <= jump;
    led(1) <= branchNe;
    led(0) <= branchLez;
 
end Behavioral;

