----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:  14:40:18 12/17/2015 
-- Module Name:  NBIT_PULSE_MANAGER - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity NBIT_PULSE_MANAGER is
    generic(
        N              : integer := 4
    );
    port(
        LOCAL_CLOCK    : IN  STD_LOGIC;    
        
        INPUT_PULSES   : IN  STD_LOGIC_VECTOR(N-1 downto 0);
        
        TAU_A          : IN  STD_LOGIC_VECTOR(15  downto 0);
        DELTA_T_A      : IN  STD_LOGIC_VECTOR(15  downto 0);
        
        TAU_B          : IN  STD_LOGIC_VECTOR(15  downto 0);
        DELTA_T_B      : IN  STD_LOGIC_VECTOR(15  downto 0);
        
        TAU_C          : IN  STD_LOGIC_VECTOR(15  downto 0);
        DELTA_T_C      : IN  STD_LOGIC_VECTOR(15  downto 0);

        TAU_D          : IN  STD_LOGIC_VECTOR(15  downto 0);
        DELTA_T_D      : IN  STD_LOGIC_VECTOR(15  downto 0);

        OUTPUT_PULSES  : OUT STD_LOGIC_VECTOR(N-1 downto 0)
    );
end NBIT_PULSE_MANAGER;

architecture Behavioral of NBIT_PULSE_MANAGER is

    component PULSE_IN_MANAGER is
        port(
            LOCAL_CLOCK : IN  STD_LOGIC;    

            PULSE_IN    : IN  STD_LOGIC;
            
            TAU         : IN  STD_LOGIC_VECTOR(15 downto 0);
            DELTA_T     : IN  STD_LOGIC_VECTOR(15 downto 0);

            PULSE_OUT   : OUT STD_LOGIC
        );
    end component;
    
    type TIME_VECTOR is array (0 to N-1) of std_logic_vector(15 downto 0);
    signal TAU     : TIME_VECTOR := (others => (others => '0'));
    signal DELTA_T : TIME_VECTOR := (others => (others => '0'));

begin

    TAU(0) <= TAU_A;
    TAU(1) <= TAU_B;
    TAU(2) <= TAU_C;
    TAU(3) <= TAU_D;
    
    DELTA_T(0) <= DELTA_T_A;
    DELTA_T(1) <= DELTA_T_B;
    DELTA_T(2) <= DELTA_T_C;
    DELTA_T(3) <= DELTA_T_D;

    N_PULSES_MANAGER:
        for i in 0 to N-1 generate
        PULSE_MANAGERS : PULSE_IN_MANAGER
            port map(
                LOCAL_CLOCK  => LOCAL_CLOCK,

                PULSE_IN     => INPUT_PULSES(i),
                
                TAU          => TAU(i),
                DELTA_T      => DELTA_T(i),
                
                PULSE_OUT    => OUTPUT_PULSES(i)
            );
    end generate N_PULSES_MANAGER;


end Behavioral;

