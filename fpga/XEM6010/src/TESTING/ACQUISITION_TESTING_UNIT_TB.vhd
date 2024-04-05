--------------------------------------------------------------------------------
-- Company: 
-- Engineer:
--
-- Create Date:   17:32:05 12/17/2015
-- Design Name:   
-- Module Name:   C:/Users/LabOpto/Dropbox/Gustavo/PROJETOS/XEM3005/ANTI_DIP_ACQUISITION_VERSION_I/ACQUISITION_TESTING_UNIT_TB.vhd
-- Project Name:  ANTI_DIP_ACQUISITION_VERSION_I
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: ACQUISITION_TESTING_UNIT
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
 
ENTITY ACQUISITION_TESTING_UNIT_TB IS
END ACQUISITION_TESTING_UNIT_TB;
 
ARCHITECTURE behavior OF ACQUISITION_TESTING_UNIT_TB IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT ACQUISITION_TESTING_UNIT
    PORT(
         LOCAL_CLOCK : IN  std_logic;
         PULSE_A : OUT  std_logic;
         PULSE_B : OUT  std_logic;
         PULSE_C : OUT  std_logic
        );
    END COMPONENT;
    

   --Inputs
   signal LOCAL_CLOCK : std_logic := '0';

 	--Outputs
   signal PULSE_A : std_logic;
   signal PULSE_B : std_logic;
   signal PULSE_C : std_logic;

   -- Clock period definitions
   constant LOCAL_CLOCK_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: ACQUISITION_TESTING_UNIT PORT MAP (
          LOCAL_CLOCK => LOCAL_CLOCK,
          PULSE_A => PULSE_A,
          PULSE_B => PULSE_B,
          PULSE_C => PULSE_C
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
      wait;
   end process;

END;
