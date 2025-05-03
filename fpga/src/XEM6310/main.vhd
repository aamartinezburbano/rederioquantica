library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.MATH_REAL.ALL;

library UNISIM;
use UNISIM.vcomponents.all;

use WORK.std_definitions.ALL;

entity main is
    generic(
        -- CLOCK CHOICE
        --    0    -> OK_HOST
        --    1    -> 100 MHz from differential pins
        LOCAL_CLOCK_SOURCE             : natural      := 1;
        -- FIFO configuration
        FIFO_WR_BITS                   : natural      := 32;
        FIFO_WR_DEPTH                  : natural      := 8192;
        FIFO_RD_BITS                   : natural      := 32;
        FIFO_RD_DEPTH                  : natural      := 8192
    );
    port(
        sys_clkp                       : IN    STD_LOGIC;
        sys_clkn                       : IN    STD_LOGIC;
        
        SMA_INPUT                      : IN    STD_LOGIC_VECTOR(3  DOWNTO 0);
        DAC_PM                         : OUT   STD_LOGIC_VECTOR(11 DOWNTO 0);
        LED                            : OUT   STD_LOGIC_VECTOR(7  DOWNTO 0);
        
        GROUND                         : OUT   STD_LOGIC_VECTOR(8  DOWNTO 0);
        
        -- BEGIN of OPAL KELLY INTERFACE
        okUH                           : IN    STD_LOGIC_VECTOR(4 DOWNTO 0);
        okHU                           : OUT   STD_LOGIC_VECTOR(2 DOWNTO 0);
        okUHU                          : INOUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        okAA                           : INOUT STD_LOGIC
        -- END of OPAL KELLY INTERFACE
    );
end main;

architecture Behavioral of main is

    -- ============================================================================================
    -- CLOCK_GEN
    -- ============================================================================================

    signal LOCAL_CLOCK                      : STD_LOGIC := '0';

    -- ============================================================================================

    -- ============================================================================================
    -- OPAL KELLY / FIFO
    -- ============================================================================================
    
    signal HOST_CLOCK                       : STD_LOGIC := '0'; -- Okay
    
    -- ============================================================================================

    attribute clock_signal                  : string;
    attribute clock_signal of LOCAL_CLOCK   : signal is "yes"; -- "{yes|no}";
    attribute clock_signal of HOST_CLOCK    : signal is "yes"; -- "{yes|no}";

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
    signal OR_RESET_ONE_SEG : std_logic := '0';

    signal COMP_ONE_SEG     : std_logic := '0';
    signal COUNTER_SEG      : unsigned(27 downto 0) := (others => '0');
    signal COUNTER_SEG_COMB : unsigned(27 downto 0) := (others => '0');

    signal LED_SEG          : unsigned(7  downto 0) := (others => '0');

    signal DAC_CTRL         : std_logic_vector( 7  downto 0) := (others => '0');
    signal DAC_VALUE_HIGH   : std_logic_vector(11  downto 0) := (others => '0');
    signal DAC_VALUE_LOW    : std_logic_vector(11  downto 0) := (others => '0');

    signal DAC_SELECT       : std_logic := '0';
    signal DAC_VALUE        : std_logic_vector(11  downto 0) := (others => '0');
    
    -- ============================================================================================
    
begin


    -- ============================================================================================
    -- BEGIN of CONTADOR DE UM SEGUNDO
    -- ============================================================================================

    one_seg_counter_process : process(LOCAL_CLOCK)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if (RESET = '1') or (COMP_ONE_SEG = '1') then
                COUNTER_SEG <= (0 => '1', others => '0');
            else
                COUNTER_SEG <= COUNTER_SEG_COMB;
            end if;
        end if;
    end process;
    
    COMP_ONE_SEG <= '1' when COUNTER_SEG = 100_000_000 else '0';
    COUNTER_SEG_COMB <= COUNTER_SEG + 1;
    
    OR_RESET_ONE_SEG <= COMP_ONE_SEG OR RESET;

    LED_SEG_PROCESS : process(LOCAL_CLOCK)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if (COMP_ONE_SEG = '1') then
                LED_SEG <= LED_SEG + 1;
            end if;            
        end if;
    end process;
    
    -- ============================================================================================
    -- BEGIN of CONTADORES DE PULSOS
    -- ============================================================================================

    u_PULSE_COUNTER_0 : entity work.contador(Behavioral)
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => OR_RESET_ONE_SEG, -- COMP_ONE_SEG,
            PULSE       => SMA_INPUT(0),
            COUNTS      => PULSE_COUNTER(0).value
        );

    u_PULSE_COUNTER_1 : entity work.contador(Behavioral)
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => OR_RESET_ONE_SEG, -- COMP_ONE_SEG,
            PULSE       => SMA_INPUT(1),
            COUNTS      => PULSE_COUNTER(1).value
        );

    u_PULSE_COUNTER_2 : entity work.contador(Behavioral)
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => OR_RESET_ONE_SEG, -- COMP_ONE_SEG,
            PULSE       => SMA_INPUT(2),
            COUNTS      => PULSE_COUNTER(2).value
        );

    u_PULSE_COUNTER_3 : entity work.contador(Behavioral)
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => OR_RESET_ONE_SEG, -- COMP_ONE_SEG,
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

    -- DAC_CTRL vem da interface Python e pode assumir os seguintes valores:
    --   0 - INDEPENDENT  => saída sempre é o valor que está na interface gráfica (DAC_VALUE_LOW)
    --   1 - COUNTS A     => dependendo do valor de SMA_INPUT(0) a saída será DAC_VALUE_LOW ou DAC_VALUE_HIGH
    --   2 - COUNTS B     => dependendo do valor de SMA_INPUT(1) a saída será DAC_VALUE_LOW ou DAC_VALUE_HIGH
    --   3 - COUNTS C     => dependendo do valor de SMA_INPUT(2) a saída será DAC_VALUE_LOW ou DAC_VALUE_HIGH
    --   4 - COUNTS D     => dependendo do valor de SMA_INPUT(3) a saída será DAC_VALUE_LOW ou DAC_VALUE_HIGH
    DAC_SELECT <= '0'          when DAC_CTRL(2 downto 0) = "000" else
                  SMA_INPUT(0) when DAC_CTRL(2 downto 0) = "001" else
                  SMA_INPUT(1) when DAC_CTRL(2 downto 0) = "010" else
                  SMA_INPUT(2) when DAC_CTRL(2 downto 0) = "011" else
                  SMA_INPUT(3);

    DAC_VALUE <= DAC_VALUE_LOW when DAC_SELECT = '0' else DAC_VALUE_HIGH;

    -- ============================================================================================

    -- ============================================================================================
    -- BEGIN of LOCAL_CLOCK
    -- ============================================================================================

    u_CLOCK_GEN : entity work.CLOCK_GEN(Behavioral)
        generic map(
            LOCAL_CLOCK_SOURCE             => LOCAL_CLOCK_SOURCE
        )
        port map(
            sys_clkp                       => sys_clkp,
            sys_clkn                       => sys_clkn,
            HOST_CLOCK                     => HOST_CLOCK,
            LOCAL_CLOCK                    => LOCAL_CLOCK
        );
    
    -- ============================================================================================

    -- ============================================================================================
    -- BEGIN of OPAL_KELLY_INTERFACE
    -- ============================================================================================

    u_OPAL_KELLY_INTERFACE : entity work.OK_INTERFACE(Behavioral)
        generic map(
            N                          => 4
        )
        port map(
            LOCAL_CLOCK                => LOCAL_CLOCK,
            HOST_CLOCK                 => HOST_CLOCK,
            okUH                       => okUH,
            okHU                       => okHU,
            okUHU                      => okUHU,
            okAA                       => okAA,
            
            -- ================================================================================================
            -- BEGIN of RRQ
            -- ================================================================================================

            RESET                      => RESET,                       -- from PC
            DAC_CTRL                   => DAC_CTRL,                    -- from PC
            DAC_VALUE_HIGH             => DAC_VALUE_HIGH,              -- from PC
            DAC_VALUE_LOW              => DAC_VALUE_LOW,               -- from PC

            COUNTS_A                   => PULSE_COUNTER(0).value_ok,   -- to   PC
            COUNTS_B                   => PULSE_COUNTER(1).value_ok,   -- to   PC
            COUNTS_C                   => PULSE_COUNTER(2).value_ok,   -- to   PC
            COUNTS_D                   => PULSE_COUNTER(3).value_ok    -- to   PC
        );

    -- ============================================================================================

    --LED <= not std_logic_vector(LED_SEG);
    LED <= not DAC_VALUE(7 downto 0);

    GROUND <= (others => '0'); -- all pins around SMA_INPUTS are set to ZERO!
    DAC_PM <= DAC_VALUE;

end Behavioral;

