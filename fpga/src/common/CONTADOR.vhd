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

    signal PULSE_DELAY        : STD_LOGIC := '0';
    signal PULSE_COUNTER_REG  : UNSIGNED(31 downto 0) := (others => '0');
    signal PULSE_COUNTER_COMB : UNSIGNED(31 downto 0) := (others => '0');

begin

    delay_process : process(LOCAL_CLOCK)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            PULSE_DELAY <= PULSE;
        end if;
    end process;

    counter_process : process(LOCAL_CLOCK, RESET)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if (RESET = '1') then
                PULSE_COUNTER_REG <= (others => '0');
            elsif (PULSE_DELAY = '0' and PULSE = '1') then
                PULSE_COUNTER_REG <= PULSE_COUNTER_COMB;
            end if;
        end if;
    end process;
    
    PULSE_COUNTER_COMB <= PULSE_COUNTER_REG + 1;
    COUNTS <= STD_LOGIC_VECTOR(PULSE_COUNTER_REG);

end Behavioral;
