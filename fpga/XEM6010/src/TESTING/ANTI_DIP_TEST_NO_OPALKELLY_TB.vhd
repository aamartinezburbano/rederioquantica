--------------------------------------------------------------------------------
-- Company: 
-- Engineer:
--
-- Create Date:   18:18:08 02/01/2016
-- Design Name:   
-- Module Name:   C:/Users/LabOpto/Dropbox/Gustavo/PROJETOS/XEM3005/ANTI_DIP_ACQUISITION_VERSION_II/ANTI_DIP_TEST_NO_OPALKELLY_TB.vhd
-- Project Name:  ANTI_DIP_ACQUISITION_VERSION_II
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: ANTI_DIP_TEST_NO_OPALKELLY
-- 
-- Dependencies:
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
-- Notes: 
-- This testbench has been automatically generated using types std_logic and
-- std_logic_vector for the ports of the unit under test.  Xilinx recommends
-- that these types always be used for the top-level I/O of a design in order
-- to guarantee that the testbench will bind correctly to the post-implementation 
-- simulation model.
--------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
 
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--USE ieee.numeric_std.ALL;
 
ENTITY ANTI_DIP_TEST_NO_OPALKELLY_TB IS
END ANTI_DIP_TEST_NO_OPALKELLY_TB;
 
ARCHITECTURE behavior OF ANTI_DIP_TEST_NO_OPALKELLY_TB IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT ANTI_DIP_TEST_NO_OPALKELLY
    PORT(
         LOCAL_CLOCK : IN  std_logic;
			RESET       : IN  STD_LOGIC;
         PULSE_A_DEBUG : OUT  std_logic;
         PULSE_B_DEBUG : OUT  std_logic;
         PULSE_C_DEBUG : OUT  std_logic;
         PULSE_D_DEBUG : OUT  std_logic;
         TAU_A : IN  std_logic_vector(15 downto 0);
         DELTA_T_A : IN  std_logic_vector(15 downto 0);
         TAU_B : IN  std_logic_vector(15 downto 0);
         DELTA_T_B : IN  std_logic_vector(15 downto 0);
         TAU_C : IN  std_logic_vector(15 downto 0);
         DELTA_T_C : IN  std_logic_vector(15 downto 0);
         TAU_D : IN  std_logic_vector(15 downto 0);
         DELTA_T_D : IN  std_logic_vector(15 downto 0);
         COUNTS_A : OUT  std_logic_vector(15 downto 0);
         COUNTS_B : OUT  std_logic_vector(15 downto 0);
         COUNTS_C : OUT  std_logic_vector(15 downto 0);
         COUNTS_D : OUT  std_logic_vector(15 downto 0);
         COUNTS_AB : OUT  std_logic_vector(15 downto 0);
         COUNTS_AC : OUT  std_logic_vector(15 downto 0);
         COUNTS_AD : OUT  std_logic_vector(15 downto 0);
         COUNTS_BC : OUT  std_logic_vector(15 downto 0);
         COUNTS_BD : OUT  std_logic_vector(15 downto 0);
         COUNTS_CD : OUT  std_logic_vector(15 downto 0);
         COUNTS_ABC : OUT  std_logic_vector(15 downto 0);
         COUNTS_ABD : OUT  std_logic_vector(15 downto 0);
         COUNTS_ACD : OUT  std_logic_vector(15 downto 0);
         COUNTS_BCD : OUT  std_logic_vector(15 downto 0);
         COUNTS_ABCD : OUT  std_logic_vector(15 downto 0)
        );
    END COMPONENT;
    

   --Inputs
   signal LOCAL_CLOCK : std_logic := '0';
	signal RESET       : STD_LOGIC := '0';
   signal TAU_A : std_logic_vector(15 downto 0) := (others => '0');
   signal DELTA_T_A : std_logic_vector(15 downto 0) := (others => '0');
   signal TAU_B : std_logic_vector(15 downto 0) := (others => '0');
   signal DELTA_T_B : std_logic_vector(15 downto 0) := (others => '0');
   signal TAU_C : std_logic_vector(15 downto 0) := (others => '0');
   signal DELTA_T_C : std_logic_vector(15 downto 0) := (others => '0');
   signal TAU_D : std_logic_vector(15 downto 0) := (others => '0');
   signal DELTA_T_D : std_logic_vector(15 downto 0) := (others => '0');

 	--Outputs
   signal PULSE_A_DEBUG : std_logic;
   signal PULSE_B_DEBUG : std_logic;
   signal PULSE_C_DEBUG : std_logic;
   signal PULSE_D_DEBUG : std_logic;
   signal COUNTS_A : std_logic_vector(15 downto 0);
   signal COUNTS_B : std_logic_vector(15 downto 0);
   signal COUNTS_C : std_logic_vector(15 downto 0);
   signal COUNTS_D : std_logic_vector(15 downto 0);
   signal COUNTS_AB : std_logic_vector(15 downto 0);
   signal COUNTS_AC : std_logic_vector(15 downto 0);
   signal COUNTS_AD : std_logic_vector(15 downto 0);
   signal COUNTS_BC : std_logic_vector(15 downto 0);
   signal COUNTS_BD : std_logic_vector(15 downto 0);
   signal COUNTS_CD : std_logic_vector(15 downto 0);
   signal COUNTS_ABC : std_logic_vector(15 downto 0);
   signal COUNTS_ABD : std_logic_vector(15 downto 0);
   signal COUNTS_ACD : std_logic_vector(15 downto 0);
   signal COUNTS_BCD : std_logic_vector(15 downto 0);
   signal COUNTS_ABCD : std_logic_vector(15 downto 0);

   -- Clock period definitions
   constant LOCAL_CLOCK_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: ANTI_DIP_TEST_NO_OPALKELLY PORT MAP (
          LOCAL_CLOCK => LOCAL_CLOCK,
			 RESET => RESET,
          PULSE_A_DEBUG => PULSE_A_DEBUG,
          PULSE_B_DEBUG => PULSE_B_DEBUG,
          PULSE_C_DEBUG => PULSE_C_DEBUG,
          PULSE_D_DEBUG => PULSE_D_DEBUG,
          TAU_A => TAU_A,
          DELTA_T_A => DELTA_T_A,
          TAU_B => TAU_B,
          DELTA_T_B => DELTA_T_B,
          TAU_C => TAU_C,
          DELTA_T_C => DELTA_T_C,
          TAU_D => TAU_D,
          DELTA_T_D => DELTA_T_D,
          COUNTS_A => COUNTS_A,
          COUNTS_B => COUNTS_B,
          COUNTS_C => COUNTS_C,
          COUNTS_D => COUNTS_D,
          COUNTS_AB => COUNTS_AB,
          COUNTS_AC => COUNTS_AC,
          COUNTS_AD => COUNTS_AD,
          COUNTS_BC => COUNTS_BC,
          COUNTS_BD => COUNTS_BD,
          COUNTS_CD => COUNTS_CD,
          COUNTS_ABC => COUNTS_ABC,
          COUNTS_ABD => COUNTS_ABD,
          COUNTS_ACD => COUNTS_ACD,
          COUNTS_BCD => COUNTS_BCD,
          COUNTS_ABCD => COUNTS_ABCD
        );

   -- Clock process definitions
   LOCAL_CLOCK_process :process
   begin
		LOCAL_CLOCK <= '0';
		wait for LOCAL_CLOCK_period/2;
		LOCAL_CLOCK <= '1';
		wait for LOCAL_CLOCK_period/2;
   end process;
 

   -- Stimulus process
   stim_proc: process
   begin		
		wait until LOCAL_CLOCK = '1';
		wait for 1300 ns;
		RESET <= '1';
		wait for 10 ns;
		RESET <= '0';
      wait;
   end process;

END;
