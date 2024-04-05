----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:  13:13:15 12/17/2015 
-- Module Name:  COINCIDENCE_COUNTER - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity COINCIDENCE_COUNTER is
    port(
        LOCAL_CLOCK : IN  STD_LOGIC;
        RESET       : IN  STD_LOGIC;
        
        VECTOR      : IN  STD_LOGIC_VECTOR(14 DOWNTO 0);

        COUNTS_A    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_B    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_C    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_D    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_AB   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_AC   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_AD   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_BC   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_BD   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_CD   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_ABC  : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_ABD  : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_ACD  : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_BCD  : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_ABCD : OUT STD_LOGIC_VECTOR(31  DOWNTO 0)
    );
end COINCIDENCE_COUNTER;

architecture Behavioral of COINCIDENCE_COUNTER is

    component COINCIDENCE_COUNTER_UNIT is
        port(
            LOCAL_CLOCK  : IN  STD_LOGIC;
            RESET        : IN  STD_LOGIC;
            
            PULSE_IN     : IN  STD_LOGIC;
            
            COINCIDENCES : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
        );
    end component;

    type VEC_COUNT is array (0 to 14) of std_logic_vector(31 downto 0);
    signal COINCIDENCE_VECTOR    : VEC_COUNT := (others => (others => '0'));
    signal COINCIDENCE_VECTOR_R1 : VEC_COUNT := (others => (others => '0'));
    signal COINCIDENCE_VECTOR_R2 : VEC_COUNT := (others => (others => '0'));
    
    signal RESET_R2 : std_logic := '0';

begin

    process(LOCAL_CLOCK)
    begin
        if(LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            RESET_R2 <= RESET;
        end if;
    end process;

    GENERATE_COINCIDENCE_COUNTERS:
        for i in 0 to 14 generate
        C_COUNTERS : COINCIDENCE_COUNTER_UNIT
            port map(
                LOCAL_CLOCK  => LOCAL_CLOCK,
                RESET        => RESET_R2,
                
                PULSE_IN     => VECTOR(i),
                
                COINCIDENCES => COINCIDENCE_VECTOR(i)
            );
    end generate GENERATE_COINCIDENCE_COUNTERS;
    
    COUNTS_A    <= COINCIDENCE_VECTOR( 0);
    COUNTS_B    <= COINCIDENCE_VECTOR( 1);
    COUNTS_C    <= COINCIDENCE_VECTOR( 2);
    COUNTS_D    <= COINCIDENCE_VECTOR( 3);
    COUNTS_AB   <= COINCIDENCE_VECTOR( 4);
    COUNTS_AC   <= COINCIDENCE_VECTOR( 5);
    COUNTS_AD   <= COINCIDENCE_VECTOR( 6);
    COUNTS_BC   <= COINCIDENCE_VECTOR( 7);
    COUNTS_BD   <= COINCIDENCE_VECTOR( 8);
    COUNTS_CD   <= COINCIDENCE_VECTOR( 9);
    COUNTS_ABC  <= COINCIDENCE_VECTOR(10);
    COUNTS_ABD  <= COINCIDENCE_VECTOR(11);
    COUNTS_ACD  <= COINCIDENCE_VECTOR(12);
    COUNTS_BCD  <= COINCIDENCE_VECTOR(13);
    COUNTS_ABCD <= COINCIDENCE_VECTOR(14);

end Behavioral;

