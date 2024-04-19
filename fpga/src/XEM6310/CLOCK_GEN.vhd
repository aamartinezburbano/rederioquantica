library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.MATH_REAL.ALL;

library UNISIM;
use UNISIM.vcomponents.all;

entity CLOCK_GEN is
    generic(
        -- CLOCK CHOICE
        --    0    -> OK_HOST
        --    1    -> 100 MHz from differential pins
        LOCAL_CLOCK_SOURCE             : natural
    );
    port(
        sys_clkp                       : IN    STD_LOGIC;
        sys_clkn                       : IN    STD_LOGIC;
        HOST_CLOCK                     : IN    STD_LOGIC;

        LOCAL_CLOCK                    : OUT   STD_LOGIC
    );
    attribute clock_signal                  : string;
    attribute clock_signal of LOCAL_CLOCK   : signal is "yes"; -- "{yes|no}";
end CLOCK_GEN;

architecture Behavioral of CLOCK_GEN is
        
    signal CLOCK_100MHz                     : STD_LOGIC := '0';
    attribute clock_signal of CLOCK_100MHz  : signal is "yes"; -- "{yes|no}";
    
begin

    GENERATE_LOCAL_CLOCK_FROM_DIFFERENTIAL_PINS : IBUFGDS 
        port map (
            I   => sys_clkp,
            IB  => sys_clkn,
            O   => CLOCK_100MHz
        );
    
    clk_gen_0 : if (LOCAL_CLOCK_SOURCE = 0) generate
        LOCAL_CLOCK <= HOST_CLOCK;
    end generate clk_gen_0;
    
    clk_gen_1 : if (LOCAL_CLOCK_SOURCE /= 0) generate
        LOCAL_CLOCK <= CLOCK_100MHz;
    end generate clk_gen_1;

end Behavioral;

