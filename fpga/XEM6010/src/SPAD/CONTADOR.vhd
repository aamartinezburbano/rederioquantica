library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity CONTADOR is
    port(
        LOCAL_CLOCK : in  STD_LOGIC;
        RESET       : in  STD_LOGIC;
        PULSE       : in  STD_LOGIC;
        COUNTS      : out STD_LOGIC_VECTOR(31 downto 0)
    );
end CONTADOR;

architecture Behavioral of CONTADOR is

    signal PULSE_DELAY   : STD_LOGIC := '0';
    signal PULSE_COUNTER : UNSIGNED(31 downto 0) := (others => '0');

begin

    process(LOCAL_CLOCK)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            PULSE_DELAY <= PULSE;
            if (RESET = '1') then
                PULSE_COUNTER <= (others => '0');
            elsif (PULSE_DELAY = '0' and PULSE = '1') then
                PULSE_COUNTER <= PULSE_COUNTER + 1;
            end if;
        end if;
    end process;
    
    COUNTS <= STD_LOGIC_VECTOR(PULSE_COUNTER);

end Behavioral;
