----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
--               Gustavo Castro do Amaral
-- Create Date:  15:26:46 12/17/2015 
-- Module Name:  main - Behavioral 
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity main is
    port(
        LOCAL_CLOCK                    : IN    STD_LOGIC;

        SMA_INPUT                      : IN    STD_LOGIC_VECTOR(3  DOWNTO 0);
        DAC_PM                         : OUT   STD_LOGIC_VECTOR(11 DOWNTO 0);
        LED                            : OUT   STD_LOGIC_VECTOR(7  DOWNTO 0);

        GROUND                         : OUT   STD_LOGIC_VECTOR(8  DOWNTO 0);

        -- BEGIN of OPAL KELLY INTERFACE
        hi_aa                          : INOUT STD_LOGIC;
        hi_muxsel                      : OUT   STD_LOGIC;
        i2c_sda                        : OUT   STD_LOGIC;
        i2c_scl                        : OUT   STD_LOGIC;
        hi_in                          : IN    STD_LOGIC_VECTOR(7  DOWNTO 0);
        hi_out                         : OUT   STD_LOGIC_VECTOR(1  DOWNTO 0);
        hi_inout                       : INOUT STD_LOGIC_VECTOR(15 DOWNTO 0)
        -- END of OPAL KELLY INTERFACE
    );
end main;

architecture Behavioral of main is

    -- ============================================================================================
    -- RRQ
    -- ============================================================================================

    type COUNTER_T is record
        value       : std_logic_vector(31 downto 0);
        value_ok    : std_logic_vector(31 downto 0);
    end record COUNTER_T;
    
    type COUNTER_ARRAY_T is array (natural range <>) of COUNTER_T;
    
    constant ZERO                           : std_logic_vector(31 downto 0) := (others => '0');
    constant COUNTER_ZERO                   : COUNTER_T := (value => ZERO, value_ok => ZERO);

    signal PULSE_COUNTER                    : COUNTER_ARRAY_T(3 downto 0) := (others => COUNTER_ZERO);
    
    signal RESET            : std_logic := '0';

    signal COMP_ONE_SEG     : std_logic := '0';
    signal COUNTER_SEG      : unsigned(27 downto 0) := (others => '0');
    signal COUNTER_SEG_COMB : unsigned(27 downto 0) := (others => '0');

    signal LED_SEG          : unsigned(7  downto 0) := (others => '0');    
    signal DAC_VALUE        : std_logic_vector(11  downto 0) := (others => '0');    
    
    -- ============================================================================================

begin

    hi_muxsel <= '0';
    i2c_sda   <= 'Z';
    i2c_scl   <= 'Z';
    
    GROUND <= (others => '0'); -- all pins around SMA_INPUTS are set to ZERO!

    -- ============================================================================================
    -- BEGIN of CONTADOR DE UM SEGUNDO
    -- ============================================================================================

    one_seg_counter_process : process(LOCAL_CLOCK)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if (COMP_ONE_SEG = '1') then
                COUNTER_SEG <= (0 => '1', others => '0');
            else
                COUNTER_SEG <= COUNTER_SEG_COMB;
            end if;      
        end if;
    end process;
    
    COMP_ONE_SEG <= '1' when COUNTER_SEG = 100_000_000 else '0';
    COUNTER_SEG_COMB <= COUNTER_SEG + 1;

    LED_SEG_PROCESS : process(LOCAL_CLOCK)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if (COMP_ONE_SEG = '1') then
                LED_SEG <= LED_SEG + 1;
            end if;            
        end if;
    end process;
    
    --LED <= not std_logic_vector(LED_SEG);
    LED <= not DAC_VALUE(7 downto 0);
    
    -- ============================================================================================
    -- BEGIN of CONTADORES DE PULSOS
    -- ============================================================================================

--    gen_counters : for IDX in 0 to 3 generate
--        pulse_counter_IDX : contador
--            port map(
--                LOCAL_CLOCK => LOCAL_CLOCK,
--                RESET       => RESET_ONE_SEG,
--                PULSE       => SMA_INPUT(IDX),
--                COUNTS      => PULSE_COUNTER(IDX)
--            );
--        
--        proc_save_data : process(LOCAL_CLOCK)
--        begin
--            if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
--                if (COMP_ONE_SEG = '1') then
--                    PULSE_COUNTER_OK(IDX) <= PULSE_COUNTER(IDX);
--                end if;
--            end if;
--        end process;
--    end generate gen_counters;

    u_PULSE_COUNTER_0 : entity work.contador(Behavioral)
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => COMP_ONE_SEG,
            PULSE       => SMA_INPUT(0),
            COUNTS      => PULSE_COUNTER(0).value
        );

    u_PULSE_COUNTER_1 : entity work.contador(Behavioral)
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => COMP_ONE_SEG,
            PULSE       => SMA_INPUT(1),
            COUNTS      => PULSE_COUNTER(1).value
        );

    u_PULSE_COUNTER_2 : entity work.contador(Behavioral)
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => COMP_ONE_SEG,
            PULSE       => SMA_INPUT(2),
            COUNTS      => PULSE_COUNTER(2).value
        );

    u_PULSE_COUNTER_3 : entity work.contador(Behavioral)
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => COMP_ONE_SEG,
            PULSE       => SMA_INPUT(3),
            COUNTS      => PULSE_COUNTER(3).value
        );
        
    proc_save_data : process(LOCAL_CLOCK)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if (COMP_ONE_SEG = '1') then
                for I in 0 to 3 loop
                    PULSE_COUNTER(I).value_ok <= PULSE_COUNTER(I).value;
                end loop;
            end if;
        end if;
    end process;

    DAC_PM <= DAC_VALUE;

    -- ============================================================================================
    -- BEGIN of OPAL_KELLY_INTERFACE
    -- ============================================================================================

    u_OPAL_KELLY_INTERFACE : entity work.OK_INTERFACE(Behavioral)
        generic map(
            N                          => 8
        )
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            hi_aa       => hi_aa,
            hi_in       => hi_in,
            hi_out      => hi_out,
            hi_inout    => hi_inout,

            -- ================================================================================================
            -- BEGIN of RRQ
            -- ================================================================================================

            RESET       => RESET,                       -- from PC
            DAC_VALUE   => DAC_VALUE,                   -- from PC
            COUNTS_A    => PULSE_COUNTER(0).value_ok,   -- to   PC
            COUNTS_B    => PULSE_COUNTER(1).value_ok,   -- to   PC
            COUNTS_C    => PULSE_COUNTER(2).value_ok,   -- to   PC
            COUNTS_D    => PULSE_COUNTER(3).value_ok    -- to   PC
        );

end Behavioral;