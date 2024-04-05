--------------------------------------------------------------------------------
-- Company: 
-- Engineer:
--
-- Create Date:   16:04:34 12/17/2015
-- Design Name:   
-- Module Name:   C:/Users/LabOpto/Dropbox/Gustavo/PROJETOS/XEM3005/ANTI_DIP_ACQUISITION_VERSION_I/ACQUISITION_UNIT_TB.vhd
-- Project Name:  ANTI_DIP_ACQUISITION_VERSION_I
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: ACQUISITION_UNIT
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
 
ENTITY ACQUISITION_UNIT_TB IS
END ACQUISITION_UNIT_TB;
 
ARCHITECTURE behavior OF ACQUISITION_UNIT_TB IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT ACQUISITION_UNIT
    PORT(
         LOCAL_CLOCK : IN  std_logic;
         RESET : IN  std_logic;
         INPUT_PULSES : IN  std_logic_vector(2 downto 0);
         TAU_A : IN  std_logic_vector(15 downto 0);
         DELTA_T_A : IN  std_logic_vector(15 downto 0);
         TAU_B : IN  std_logic_vector(15 downto 0);
         DELTA_T_B : IN  std_logic_vector(15 downto 0);
         TAU_C : IN  std_logic_vector(15 downto 0);
         DELTA_T_C : IN  std_logic_vector(15 downto 0);
         COUNTS_A : OUT  std_logic_vector(15 downto 0);
         COUNTS_B : OUT  std_logic_vector(15 downto 0);
         COUNTS_C : OUT  std_logic_vector(15 downto 0);
         COUNTS_AB : OUT  std_logic_vector(15 downto 0);
         COUNTS_AC : OUT  std_logic_vector(15 downto 0);
         COUNTS_BC : OUT  std_logic_vector(15 downto 0);
         COUNTS_ABC : OUT  std_logic_vector(15 downto 0)
        );
    END COMPONENT;
    

   --Inputs
   signal LOCAL_CLOCK : std_logic := '0';
   signal RESET : std_logic := '0';
   signal INPUT_PULSES : std_logic_vector(2 downto 0) := (others => '0');
   signal TAU_A : std_logic_vector(15 downto 0) := (others => '0');
   signal DELTA_T_A : std_logic_vector(15 downto 0) := (others => '0');
   signal TAU_B : std_logic_vector(15 downto 0) := (others => '0');
   signal DELTA_T_B : std_logic_vector(15 downto 0) := (others => '0');
   signal TAU_C : std_logic_vector(15 downto 0) := (others => '0');
   signal DELTA_T_C : std_logic_vector(15 downto 0) := (others => '0');

 	--Outputs
   signal COUNTS_A : std_logic_vector(15 downto 0);
   signal COUNTS_B : std_logic_vector(15 downto 0);
   signal COUNTS_C : std_logic_vector(15 downto 0);
   signal COUNTS_AB : std_logic_vector(15 downto 0);
   signal COUNTS_AC : std_logic_vector(15 downto 0);
   signal COUNTS_BC : std_logic_vector(15 downto 0);
   signal COUNTS_ABC : std_logic_vector(15 downto 0);

   -- Clock period definitions
   constant LOCAL_CLOCK_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: ACQUISITION_UNIT PORT MAP (
          LOCAL_CLOCK => LOCAL_CLOCK,
          RESET => RESET,
          INPUT_PULSES => INPUT_PULSES,
          TAU_A => TAU_A,
          DELTA_T_A => DELTA_T_A,
          TAU_B => TAU_B,
          DELTA_T_B => DELTA_T_B,
          TAU_C => TAU_C,
          DELTA_T_C => DELTA_T_C,
          COUNTS_A => COUNTS_A,
          COUNTS_B => COUNTS_B,
          COUNTS_C => COUNTS_C,
          COUNTS_AB => COUNTS_AB,
          COUNTS_AC => COUNTS_AC,
          COUNTS_BC => COUNTS_BC,
          COUNTS_ABC => COUNTS_ABC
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
      TAU_A     <= X"0010";
		DELTA_T_A <= X"0005";
		TAU_B     <= X"000B";
		DELTA_T_B <= X"0005";
		TAU_C     <= X"0020";
		DELTA_T_C <= X"0005";
		wait for LOCAL_CLOCK_period*10;

		wait until LOCAL_CLOCK = '1';
		
		INPUT_PULSES <= "001";
		wait for LOCAL_CLOCK_period*2;
		INPUT_PULSES <= "011";
		wait for LOCAL_CLOCK_period*2;
		INPUT_PULSES <= "110";
		wait for LOCAL_CLOCK_period*1;
		INPUT_PULSES <= "000";
		
		wait for 500 ns;
		RESET <= '1';
		wait for 10 ns;
		RESET <= '0';
   end process;

END;
