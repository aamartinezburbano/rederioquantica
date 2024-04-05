--------------------------------------------------------------------------------
-- Company: 
-- Engineer:
--
-- Create Date:   12:46:24 12/17/2015
-- Design Name:   
-- Module Name:   C:/Users/LabOpto/Dropbox/Gustavo/PROJETOS/XEM3005/ANTI_DIP_ACQUISITION_VERSION_I/PULSE_FORMATTER_TB.vhd
-- Project Name:  ANTI_DIP_ACQUISITION_VERSION_I
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: PULSE_FORMATTER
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
 
ENTITY PULSE_FORMATTER_TB IS
END PULSE_FORMATTER_TB;
 
ARCHITECTURE behavior OF PULSE_FORMATTER_TB IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT PULSE_FORMATTER
    PORT(
         LOCAL_CLOCK : IN  std_logic;
         PULSE_IN : IN  std_logic;
         PULSE_OUT : OUT  std_logic
        );
    END COMPONENT;
    

   --Inputs
   signal LOCAL_CLOCK : std_logic := '0';
   signal PULSE_IN : std_logic := '0';

 	--Outputs
   signal PULSE_OUT : std_logic;

   -- Clock period definitions
   constant LOCAL_CLOCK_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: PULSE_FORMATTER PORT MAP (
          LOCAL_CLOCK => LOCAL_CLOCK,
          PULSE_IN => PULSE_IN,
          PULSE_OUT => PULSE_OUT
        );

   -- Clock process definitions
   LOCAL_CLOCK_process :process
   begin
		LOCAL_CLOCK <= '1';
		wait for LOCAL_CLOCK_period/2;
		LOCAL_CLOCK <= '0';
		wait for LOCAL_CLOCK_period/2;
   end process;
 

   -- Stimulus process
   stim_proc: process
   begin		
      wait until LOCAL_CLOCK = '1';
		wait for 20 ns;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*1;
		PULSE_IN <= '0';
		
		wait for LOCAL_CLOCK_period*10;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*2;
		PULSE_IN <= '0';
		
		wait for LOCAL_CLOCK_period*10;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*3;
		PULSE_IN <= '0';
		
		wait for LOCAL_CLOCK_period*10;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*4;
		PULSE_IN <= '0';
   end process;

END;
