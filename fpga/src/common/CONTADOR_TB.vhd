LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
 
ENTITY CONTADOR_TB IS
END CONTADOR_TB;
 
ARCHITECTURE behavior OF CONTADOR_TB IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT CONTADOR
    PORT(
         LOCAL_CLOCK : IN  std_logic;
         RESET : IN  std_logic;
         PULSE : IN  std_logic;
         COUNTS : OUT  std_logic_vector(31 downto 0)
        );
    END COMPONENT;
    

   --Inputs
   signal LOCAL_CLOCK : std_logic := '0';
   signal RESET : std_logic := '0';
   signal PULSE : std_logic := '0';

 	--Outputs
   signal COUNTS : std_logic_vector(31 downto 0);

   -- Clock period definitions
   constant LOCAL_CLOCK_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: CONTADOR PORT MAP (
          LOCAL_CLOCK => LOCAL_CLOCK,
          RESET => RESET,
          PULSE => PULSE,
          COUNTS => COUNTS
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
        RESET <= '1';
        wait for 100 ns;
        RESET <= '0';
        wait for 100 ns;

        for I in 0 to 10 loop -- 10 seconds
            for J in 0 to 1000 loop -- 1000 loops of 1000 Hz
                PULSE <= '1';
                wait for 100 ns;
                PULSE <= '0';
                wait for 999900 ns;
            end loop;
            RESET <= '1';
            wait for 100 ns;
            RESET <= '0';
            wait for 100 ns;
        end loop;

        wait;
    end process;

END;
