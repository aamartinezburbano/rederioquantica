--------------------------------------------------------------------------------
-- Company: 
-- Engineer:
--
-- Create Date:   14:54:26 12/17/2015
-- Design Name:   
-- Module Name:   C:/Users/LabOpto/Dropbox/Gustavo/PROJETOS/XEM3005/ANTI_DIP_ACQUISITION_VERSION_I/NBIT_PULSE_MANAGER_TB.vhd
-- Project Name:  ANTI_DIP_ACQUISITION_VERSION_I
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: NBIT_PULSE_MANAGER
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
 
ENTITY NBIT_PULSE_MANAGER_TB IS
END NBIT_PULSE_MANAGER_TB;
 
ARCHITECTURE behavior OF NBIT_PULSE_MANAGER_TB IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT NBIT_PULSE_MANAGER
    PORT(
         LOCAL_CLOCK : IN  std_logic;
         INPUT_PULSES : IN  std_logic_vector(2 downto 0);
         TAU : IN  std_logic_vector(9 downto 0);
         DELTA_T : IN  std_logic_vector(9 downto 0);
         OUTPUT_PULSES : OUT  std_logic_vector(2 downto 0)
        );
    END COMPONENT;
    

   --Inputs
   signal LOCAL_CLOCK : std_logic := '0';
   signal INPUT_PULSES : std_logic_vector(2 downto 0) := (others => '0');
   signal TAU : std_logic_vector(9 downto 0) := (others => '0');
   signal DELTA_T : std_logic_vector(9 downto 0) := (others => '0');

 	--Outputs
   signal OUTPUT_PULSES : std_logic_vector(2 downto 0);

   -- Clock period definitions
   constant LOCAL_CLOCK_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: NBIT_PULSE_MANAGER PORT MAP (
          LOCAL_CLOCK => LOCAL_CLOCK,
          INPUT_PULSES => INPUT_PULSES,
          TAU => TAU,
          DELTA_T => DELTA_T,
          OUTPUT_PULSES => OUTPUT_PULSES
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
		TAU     <= "00" & X"14";
		DELTA_T <= "00" & X"05";
		wait for LOCAL_CLOCK_period*10;

		wait until LOCAL_CLOCK = '1';
		
		INPUT_PULSES <= "001";
		wait for LOCAL_CLOCK_period*2;
		INPUT_PULSES <= "011";
		wait for LOCAL_CLOCK_period*2;
		INPUT_PULSES <= "110";
		wait for LOCAL_CLOCK_period*1;
		INPUT_PULSES <= "000";


      wait;
   end process;

END;
