--------------------------------------------------------------------------------
-- Company: 
-- Engineer:
--
-- Create Date:   15:23:57 12/17/2015
-- Design Name:   
-- Module Name:   C:/Users/LabOpto/Dropbox/Gustavo/PROJETOS/XEM3005/ANTI_DIP_ACQUISITION_VERSION_I/COINCIDENCE_MANAGER_TB.vhd
-- Project Name:  ANTI_DIP_ACQUISITION_VERSION_I
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: COINCIDENCE_MANAGER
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
 
ENTITY COINCIDENCE_MANAGER_TB IS
END COINCIDENCE_MANAGER_TB;
 
ARCHITECTURE behavior OF COINCIDENCE_MANAGER_TB IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT COINCIDENCE_MANAGER
    PORT(
         LOCAL_CLOCK : IN  std_logic;
         RESET : IN  std_logic;
         PULSE_VECTOR : IN  std_logic_vector(2 downto 0);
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
   signal PULSE_VECTOR : std_logic_vector(2 downto 0) := (others => '0');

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
   uut: COINCIDENCE_MANAGER PORT MAP (
          LOCAL_CLOCK => LOCAL_CLOCK,
          RESET => RESET,
          PULSE_VECTOR => PULSE_VECTOR,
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
		wait until LOCAL_CLOCK = '1';
		
      for i in 0 to 40 loop
			wait for 20 ns;
			PULSE_VECTOR <= "111";
			wait for 10 ns;
			PULSE_VECTOR <= "000";
			wait for 20 ns;
		end loop;
		
		wait for 50 ns;
		RESET <= '1';
		wait for 10 ns;
		RESET <= '0';
		wait for 100 ns;
		
		for i in 0 to 40 loop
			wait for 20 ns;
			PULSE_VECTOR <= "110";
			wait for 10 ns;
			PULSE_VECTOR <= "000";
			wait for 20 ns;
		end loop;
		
		wait for 50 ns;
		RESET <= '1';
		wait for 10 ns;
		RESET <= '0';
		wait for 100 ns;
		
		wait;
   end process;

END;
