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
           writeAddress: in std_logic_vector(4 downto 0);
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
        lezDetector: out std_logic;
        ALURes: out std_logic_vector(31 downto 0);
        rt: in std_logic_vector(4 downto 0);
        rd: in std_logic_vector(4 downto 0);
        regDst: in std_logic;
        regDestination: out std_logic_vector(4 downto 0));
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
signal zeroDetector, lezDetector: std_logic;
signal indexPlus4: std_logic_vector(31 downto 0);
signal rd, rt, regDestination: std_logic_vector(4 downto 0);

--PIPELINE REGISTER

--IF/ID
signal PCPlus4_IF_ID,  Instruction_IF_ID: std_logic_vector(31 downto 0);

--ID/EX
signal PCPlus4_ID_EX, RD1_ID_EX, RD2_ID_EX, ExtImm_ID_EX: std_logic_vector(31 downto 0);
signal rd_ID_EX, rt_ID_EX: std_logic_vector(4 downto 0);
signal func_ID_EX: std_logic_vector(5 downto 0); 
signal sa_ID_EX: std_logic_vector(4 downto 0); 
signal branchNe_ID_EX, branchLez_ID_EX, MemToReg_ID_EX, RegWrite_ID_EX, MemWrite_ID_EX, Branch_ID_EX, ALUSrc_ID_EX, RegDst_ID_EX: std_logic;
signal ALUOp_ID_EX: std_logic_vector(1 downto 0);

--EX/MEM
signal branchAddr_EX_MEM, ALURes_EX_MEM, RD2_EX_MEM: std_logic_vector(31 downto 0);
signal wa_EX_MEM: std_logic_vector(4 downto 0);
signal lez_EX_MEM,  lezDetector_EX_MEM, zeroDetector_EX_MEM, MemToReg_EX_MEM, RegWrite_EX_MEM, branch_EX_MEM, branchNe_EX_MEM, branchLez_EX_MEM, MemWrite_EX_MEM: std_logic; 

--MEM/WB
signal MemData_MEM_WB, ALURes_MEM_WB: std_logic_vector(31 downto 0);
signal wa_MEM_WB: std_logic_vector(4 downto 0);
signal RegWrite_MEM_WB, MemToReg_MEM_WB: std_logic;

begin
 
    if_mpg: MPG port map(btn => btn(0), clk => clk, enable => enable);
    ts_rst_mpg: MPG port map(btn => btn(1), clk => clk, enable => reset);
--  instr_fetch: iFetch port map(x"00000000", x"00000010", sw(0), sw(1), enable, instruction, index, clk, reset);
--    instr_fetch: iFetch port map(x"00000000", x"00000010", sw(0), jump, enable, instruction, index, clk, reset);
    instr_fetch: iFetch port map(clk, reset, enable, branchAddr_EX_MEM, jumpAddr, jump, PCSrc, instruction, index);
    instr_decode: iDecode port map(Instr => instruction_IF_ID(25 downto 0), writeAddress => WA_MEM_WB, clk => clk, en => enable, write_data => wd, register_write => regWrite_MEM_WB, read_data1 => rd1, read_data2 => rd2, extOp => extOp, ext_imm => ext_imm, func => func, sa => sa, rt => rt, rd => rd);
    uc: unitControl port map(instruction_IF_ID(31 downto 26), clk, regDst, extOp, ALUSrc, branch, jump, ALUOp, memWrite, memtoReg, regWrite, branchLez, branchNe);
    ssd_if: SSD port map(clk, digits, an, cat);
    alu_portmap: ALU port map(rd1_ID_EX, rd2_ID_EX, ALUSrc_ID_EX, extImm_ID_EX, sa_ID_EX, func_ID_EX, ALUOp_ID_EX, PCPLUS4_ID_eX, branchAddr, zeroDetector, lezDetector, ALURes, rt_ID_EX, rd_ID_EX, regDst_ID_EX, regDestination);
    memData_pm: dataMemory port map(clk, enable, ALURes_EX_MEM, rd2_EX_MEM, memWrite_EX_MEM, memData, ALUResOut);

 
    --WRITE BACK
    with MemToReg_MEM_WB select  
        wd <= AluRes_MEM_WB when '0',
              memData_MEM_WB when '1',
              (others => 'X') when others;

PCSrc <= ((branch_EX_MEM and zeroDetector_EX_MEM) or (not zeroDetector_EX_MEM and branchNe_EX_MEM) or (lezDetector_EX_MEM and branchLez_EX_MEM));
jumpAddr <= PCPlus4_IF_ID(31 downto 28) & instruction_IF_ID(25 downto 0) & "00";
--jumpAddr <= "000000" & instruction(25 downto 0);

    process(clk)
    begin
        if rising_edge(clk) and enable = '1' then
            --IF/ID
            PCPlus4_IF_ID <= index;
            Instruction_IF_ID <= Instruction;

            --ID/EX, ACUM AICI SE CALC ADRESA DE BRANCH
            PCPlus4_ID_EX <= PCPlus4_IF_ID;
            RD1_ID_EX <= RD1;
            RD2_ID_EX <= RD2;
            func_ID_EX <= func;
            sa_ID_EX <= sa;
            ExtImm_ID_EX <= ext_imm;
            rt_ID_EX <= rt;
            rd_ID_EX <= rd;
            
             MemToReg_ID_EX <= MemtoReg;
             RegWrite_ID_EX <= RegWrite;
             MemWrite_ID_EX <= MemWrite;
             Branch_ID_EX <= branch;
             ALUSrc_ID_EX <= ALUSrc;
             RegDst_ID_EX <= RegDst;
             ALUOp_ID_EX <= ALUOp;
             branchNe_ID_EX <= branchNe;
             branchLez_ID_EX <= branchLez;
         
            --EX/MEM, ACUM REGSITRUL DESINTATIE SE ALEGE IN ID, NU IN IF FIX LA INTRAREA IN REGISTER FILE
            BranchAddr_EX_MEM <= branchAddr; 
            ALURes_EX_MEM <= ALURes;
            ZeroDetector_EX_MEM <= zeroDetector;
            lezDetector_EX_MEM <= lezDetector;
            RD2_EX_MEM <= RD2_ID_EX;
            WA_EX_MEM <= regDestination;
            
            MemToReg_EX_MEM <= MemToReg_ID_EX;
            RegWrite_EX_MEM <= RegWrite_ID_EX;
            branch_EX_MEM <= Branch_ID_EX;
            branchNe_EX_MEM <= branchNe_ID_EX;
            branchLez_EX_MEM <= branchLez_ID_EX;
            MemWrite_EX_MEM <= MemWrite_ID_EX;
            
            --MEM/WB
            MemData_MEM_WB <= MemData;
            ALURes_MEM_WB <= ALUResOut;
            WA_MEM_WB <= WA_EX_MEM;
            
            MemToReg_MEM_WB <= MemToReg_EX_MEM;
            RegWrite_MEM_WB <= RegWrite_EX_MEM;
        end if;
    end process;
    

    process(clk)
    begin
        case sw(3 downto 0) is
            when "0000" => digits <= instruction;
            when "0001" => digits <= index;
            when "0010" => digits <= RD1_ID_EX;
            when "0011" => digits <= RD2_ID_EX;
            when "0100" => digits <= ExtImm_ID_EX;
            when "0101" => digits <= ALURes;
            when "0110" => digits <= memData;
            when "0111" => digits <= wd;
            --rezultatul final
            when "1000" => digits <= RD2_EX_MEM;
            when others => digits <= x"00000000";
        end case;
    end process;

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

