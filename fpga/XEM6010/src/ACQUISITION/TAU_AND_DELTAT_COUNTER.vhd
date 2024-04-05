----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:  16:15:11 12/16/2015 
-- Module Name:  TAU_AND_DELTAT_COUNTER - Behavioral 
----------------------------------------------------------------------------------
-- IMPORTANT:
--   Tau is the delay between PulseIn and PulseOut!
--   Ex: Tau = 5, means that PulseOut will go to '1' after Tau+1 = 6 clocks!
--                _______
-- PULSE_IN   ___|       |________________________________________________________
--                                            ___________________
-- PULSE_OUT  ___<- clk -><------ Tau ------>|      Delta_T      |________________
--
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity TAU_AND_DELTAT_COUNTER is
    Port(
            LOCAL_CLOCK : in  STD_LOGIC;
            PULSE_IN    : in  STD_LOGIC;
            TAU         : in  STD_LOGIC_VECTOR(15 downto 0);
            DELTA_T     : in  STD_LOGIC_VECTOR(15 downto 0);
            PULSE_OUT   : out STD_LOGIC
    );
end TAU_AND_DELTAT_COUNTER;

architecture Behavioral of TAU_AND_DELTAT_COUNTER is

    COMPONENT TAU_COUNTER
    PORT(
        LOCAL_CLOCK : IN std_logic;
        PULSE_IN : IN std_logic;
        TAU : IN std_logic_vector(15 downto 0);          
        PULSE_OUT : OUT std_logic
        );
    END COMPONENT;

    COMPONENT DELTAT_COUNTER
    PORT(
        LOCAL_CLOCK : IN std_logic;
        PULSE_IN : IN std_logic;
        DELTA_T : IN std_logic_vector(15 downto 0);          
        PULSE_OUT : OUT std_logic
        );
    END COMPONENT;

    signal TAU_PULSE_OUT : STD_LOGIC := '0';

begin

    Inst_Tau_Counter: TAU_COUNTER
        PORT MAP(
            LOCAL_CLOCK => LOCAL_CLOCK,
            PULSE_IN => PULSE_IN,
            TAU => TAU,
            PULSE_OUT => TAU_PULSE_OUT
        );
    
    Inst_DeltaT_Counter: DELTAT_COUNTER
        PORT MAP(
            LOCAL_CLOCK => LOCAL_CLOCK,
            PULSE_IN => TAU_PULSE_OUT,
            DELTA_T => DELTA_T,
            PULSE_OUT => PULSE_OUT
        );

end Behavioral;

