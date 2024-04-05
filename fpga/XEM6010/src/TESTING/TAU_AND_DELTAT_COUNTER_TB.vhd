--------------------------------------------------------------------------------
-- Company: 
-- Engineer:
--
-- Create Date:   12:54:53 12/17/2015
-- Design Name:   
-- Module Name:   C:/Users/LabOpto/Dropbox/Gustavo/PROJETOS/XEM3005/ANTI_DIP_ACQUISITION_VERSION_I/TAU_AND_DELTAT_COUNTER_TB.vhd
-- Project Name:  ANTI_DIP_ACQUISITION_VERSION_I
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: TAU_AND_DELTAT_COUNTER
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
 
ENTITY TAU_AND_DELTAT_COUNTER_TB IS
END TAU_AND_DELTAT_COUNTER_TB;
 
ARCHITECTURE behavior OF TAU_AND_DELTAT_COUNTER_TB IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT TAU_AND_DELTAT_COUNTER
    PORT(
         LOCAL_CLOCK : IN  std_logic;
         PULSE_IN : IN  std_logic;
         TAU : IN  std_logic_vector(9 downto 0);
         DELTA_T : IN  std_logic_vector(9 downto 0);
         PULSE_OUT : OUT  std_logic
        );
    END COMPONENT;
    

   --Inputs
   signal LOCAL_CLOCK : std_logic := '0';
   signal PULSE_IN : std_logic := '0';
   signal TAU : std_logic_vector(9 downto 0) := (others => '0');
   signal DELTA_T : std_logic_vector(9 downto 0) := (others => '0');

 	--Outputs
   signal PULSE_OUT : std_logic;

   -- Clock period definitions
   constant LOCAL_CLOCK_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: TAU_AND_DELTAT_COUNTER PORT MAP (
          LOCAL_CLOCK => LOCAL_CLOCK,
          PULSE_IN => PULSE_IN,
          TAU => TAU,
          DELTA_T => DELTA_T,
          PULSE_OUT => PULSE_OUT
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
      -- hold reset state for 100 ns.
      wait for 100 ns;
		
		wait until LOCAL_CLOCK = '1';
		
		report "Tau = 5     Delta_T = 8";
		TAU     <= "00" & X"05";
		DELTA_T <= "00" & X"08";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

      wait for 200 ns;
		report "Tau = 5     Delta_T = 8";
		TAU     <= "00" & X"05";
		DELTA_T <= "00" & X"08";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*18;
		report "Tau = 0     Delta_T = 0";
		TAU     <= "00" & X"00";
		DELTA_T <= "00" & X"00";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*8;
		report "Tau = 0     Delta_T = 1";
		TAU     <= "00" & X"00";
		DELTA_T <= "00" & X"01";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*8;
		report "Tau = 0     Delta_T = 2";
		TAU     <= "00" & X"00";
		DELTA_T <= "00" & X"02";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*8;
		report "Tau = 0     Delta_T = 3";
		TAU     <= "00" & X"00";
		DELTA_T <= "00" & X"03";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*8;
		report "Tau = 0     Delta_T = 4";
		TAU     <= "00" & X"00";
		DELTA_T <= "00" & X"04";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*8;
		report "Tau = 1     Delta_T = 4";
		TAU     <= "00" & X"01";
		DELTA_T <= "00" & X"04";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*8;
		report "Tau = 2     Delta_T = 4";
		TAU     <= "00" & X"02";
		DELTA_T <= "00" & X"04";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*8;
		report "Tau = 3     Delta_T = 4";
		TAU     <= "00" & X"03";
		DELTA_T <= "00" & X"04";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*8;
		report "Tau = 4     Delta_T = 4";
		TAU     <= "00" & X"04";
		DELTA_T <= "00" & X"04";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '0';



		wait for LOCAL_CLOCK_period*48;
		report "=> Cuidar com PulseIn longos!!!!";
		report "Tau = 0     Delta_T = 1";
		TAU     <= "00" & X"00";
		DELTA_T <= "00" & X"01";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*10;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*2;
		report "Tau = 1     Delta_T = 1";
		TAU     <= "00" & X"01";
		DELTA_T <= "00" & X"01";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*10;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*2;
		report "Tau = 1     Delta_T = 2";
		TAU     <= "00" & X"01";
		DELTA_T <= "00" & X"02";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*10;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*2;
		report "Tau = 1     Delta_T = 3";
		TAU     <= "00" & X"01";
		DELTA_T <= "00" & X"03";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*10;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*2;
		report "Tau = 1     Delta_T = 4";
		TAU     <= "00" & X"01";
		DELTA_T <= "00" & X"04";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*10;
		PULSE_IN <= '0';

		wait for LOCAL_CLOCK_period*2;
		report "Tau = 1     Delta_T = 5";
		TAU     <= "00" & X"01";
		DELTA_T <= "00" & X"05";
		wait for LOCAL_CLOCK_period;
		PULSE_IN <= '1';
		wait for LOCAL_CLOCK_period*10;
		PULSE_IN <= '0';
   end process;

END;
