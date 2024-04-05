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
        LOCAL_CLOCK  : IN    STD_LOGIC;

        SMA_INPUT    : IN    STD_LOGIC_VECTOR(3  DOWNTO 0);
        DAC_PM       : OUT   STD_LOGIC_VECTOR(11 DOWNTO 0);
        LED          : OUT   STD_LOGIC_VECTOR(7  DOWNTO 0);

        hi_aa        : INOUT STD_LOGIC;
        hi_muxsel    : OUT   STD_LOGIC;
        i2c_sda      : OUT   STD_LOGIC;
        i2c_scl      : OUT   STD_LOGIC;

        hi_in        : IN    STD_LOGIC_VECTOR(7  DOWNTO 0);
        hi_out       : OUT   STD_LOGIC_VECTOR(1  DOWNTO 0);
        hi_inout     : INOUT STD_LOGIC_VECTOR(15 DOWNTO 0)
    );
end main;

architecture Behavioral of main is

    component clkgen
        port(
            CLK_IN100   : in  std_logic;
            CLK_OUT250  : out std_logic;
            RESET       : in  std_logic;
            LOCKED      : out std_logic
        );
    end component;

    component CONTADOR is
        port(
            LOCAL_CLOCK : in  STD_LOGIC;
            RESET       : in  STD_LOGIC;
            PULSE       : in  STD_LOGIC;
            COUNTS      : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component ANTI_DIP_OPAL_KELLY is
        port(
            LOCAL_CLOCK : IN    STD_LOGIC;
            
            RESET       : OUT   STD_LOGIC;
            DAC_VALUE   : OUT   STD_LOGIC_VECTOR(11  DOWNTO 0);
            
            COUNTS_A    : IN    STD_LOGIC_VECTOR(31  downto 0);
            COUNTS_B    : IN    STD_LOGIC_VECTOR(31  downto 0);
            COUNTS_C    : IN    STD_LOGIC_VECTOR(31  downto 0);
            COUNTS_D    : IN    STD_LOGIC_VECTOR(31  downto 0);

            hi_aa       : INOUT STD_LOGIC;
            hi_in       : IN    STD_LOGIC_VECTOR(7  DOWNTO 0);
            hi_out      : OUT   STD_LOGIC_VECTOR(1  DOWNTO 0);
            hi_inout    : INOUT STD_LOGIC_VECTOR(15 DOWNTO 0)
        );
    end component;
    
    constant ZERO           : std_logic_vector(31 downto 0) := (others => '0');

    type COUNTER_T is array (0 to 3) of std_logic_vector(31 downto 0);
    signal PULSE_COUNTER    : COUNTER_T := (others => ZERO);
    signal PULSE_COUNTER_OK : COUNTER_T := (others => ZERO);

    signal RESET            : std_logic := '0';
    signal CLK250           : std_logic := '0';
    signal CLK_LOCKED       : std_logic := '0';
    
    signal RESET_ONE_SEG    : std_logic := '0';
    signal COMP_ONE_SEG     : std_logic := '0';
    signal COUNTER_SEG      : unsigned(27 downto 0) := (others => '0');
    
    signal LED_SEG          : unsigned(7  downto 0) := (others => '0');    

    signal DAC_VALUE        : std_logic_vector(11  downto 0) := (others => '0');    

begin

--    gen250mhz : clkgen
--        port map(
--            CLK_IN100   => LOCAL_CLOCK,
--            CLK_OUT250  => CLK250,
--            RESET       => '0',
--            LOCKED      => CLK_LOCKED
--        );

    hi_muxsel <= '0';
    i2c_sda   <= 'Z'; 
    i2c_scl   <= 'Z'; 

    gen_counters : for IDX in 0 to 3 generate
        pulse_counter_IDX : contador
            port map(
                LOCAL_CLOCK => LOCAL_CLOCK,
                RESET       => RESET_ONE_SEG,
                PULSE       => SMA_INPUT(IDX),
                COUNTS      => PULSE_COUNTER(IDX)
            );
        
        proc_save_data : process(LOCAL_CLOCK)
        begin
            if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
                if (COMP_ONE_SEG = '1') then
                    PULSE_COUNTER_OK(IDX) <= PULSE_COUNTER(IDX);
                end if;
            end if;
        end process;
    end generate gen_counters;

    counter_one_seg_process : process(LOCAL_CLOCK)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if (COMP_ONE_SEG = '1') then
                RESET_ONE_SEG <= '1';
                COUNTER_SEG <= (others => '0');
            else
                RESET_ONE_SEG <= '0';
                COUNTER_SEG <= COUNTER_SEG + 1;
            end if;      
        end if;
    end process;

    COMP_ONE_SEG <= '1' when COUNTER_SEG = 100_000_000 else '0';

    LED_SEG_PROCESS : process(LOCAL_CLOCK)
    begin
        if (LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if (COMP_ONE_SEG = '1') then
                LED_SEG <= LED_SEG + 1;
            end if;            
        end if;
    end process;
    
    LED <= not std_logic_vector(LED_SEG);
--    LED <= not DAC_VALUE(7 downto 0);
    
    DAC_PM <= DAC_VALUE;

--    pulse_counter0 : contador
--        port map(
--            LOCAL_CLOCK => LOCAL_CLOCK,
--            RESET       => RESET,
--            PULSE       => SMA_INPUT(0),
--            COUNTS      => PULSE_COUNTER(0)
--        );
--
--    pulse_counter1 : contador
--        port map(
--            LOCAL_CLOCK => LOCAL_CLOCK,
--            RESET       => RESET,
--            PULSE       => SMA_INPUT(1),
--            COUNTS      => PULSE_COUNTER(1)
--        );
--
--    pulse_counter2 : contador
--        port map(
--            LOCAL_CLOCK => LOCAL_CLOCK,
--            RESET       => RESET,
--            PULSE       => SMA_INPUT(2),
--            COUNTS      => PULSE_COUNTER(2)
--        );
--
--    pulse_counter3 : contador
--        port map(
--            LOCAL_CLOCK => LOCAL_CLOCK,
--            RESET       => RESET,
--            PULSE       => SMA_INPUT(3),
--            COUNTS      => PULSE_COUNTER(3)
--        );

    OK : ANTI_DIP_OPAL_KELLY
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => RESET,

            DAC_VALUE   => DAC_VALUE,

            COUNTS_A    => PULSE_COUNTER_OK(0),
            COUNTS_B    => PULSE_COUNTER_OK(1),
            COUNTS_C    => PULSE_COUNTER_OK(2),
            COUNTS_D    => PULSE_COUNTER_OK(3),

            hi_aa       => hi_aa,
            hi_in       => hi_in,
            hi_out      => hi_out,
            hi_inout    => hi_inout
        );

end Behavioral;