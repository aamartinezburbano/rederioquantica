--------------------------------------------------------------------------------
-- Company: 
-- Engineer:
--
-- Create Date:   15:46:17 12/17/2015
-- Design Name:   
-- Module Name:   C:/Users/LabOpto/Dropbox/Gustavo/PROJETOS/XEM3005/ANTI_DIP_ACQUISITION_VERSION_I/COINCIDENCE_UNIT_TB.vhd
-- Project Name:  ANTI_DIP_ACQUISITION_VERSION_I
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: COINCIDENCE_UNIT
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
 
ENTITY COINCIDENCE_UNIT_TB IS
END COINCIDENCE_UNIT_TB;
 
ARCHITECTURE behavior OF COINCIDENCE_UNIT_TB IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT COINCIDENCE_UNIT
    PORT(
         LOCAL_CLOCK : IN  std_logic;
         PULSE_VECTOR : IN  std_logic_vector(2 downto 0);
         VECTOR : OUT  std_logic_vector(6 downto 0)
        );
    END COMPONENT;
    

   --Inputs
   signal LOCAL_CLOCK : std_logic := '0';
   signal PULSE_VECTOR : std_logic_vector(2 downto 0) := (others => '0');

 	--Outputs
   signal VECTOR : std_logic_vector(6 downto 0);

   -- Clock period definitions
   constant LOCAL_CLOCK_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: COINCIDENCE_UNIT PORT MAP (
          LOCAL_CLOCK => LOCAL_CLOCK,
          PULSE_VECTOR => PULSE_VECTOR,
          VECTOR => VECTOR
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
		
      for i in 0 to 40 loop
			wait for 20 ns;
			PULSE_VECTOR <= "111";
			wait for 20 ns;
			PULSE_VECTOR <= "000";
			wait for 20 ns;
		end loop;
		
		wait;
   end process;

END;
