----------------------------------------------------------------------------------
-- Company:        CETUC - Optoelectronics Laboratory
-- Engineer:       Felipe Calliari
-- Create Date:    16:11:39 12/17/2015 
-- Module Name:    OK_INTERFACE - Behavioral 
-- Project Name:   IPCD_QUAD
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity OK_INTERFACE is
    generic(
        N                              : natural
    );
    port(
        LOCAL_CLOCK                    : IN    STD_LOGIC;

        -- ====================================================================================
        -- BEGIN of OPAL KELLY INTERFACE
        -- ====================================================================================

        hi_aa                          : INOUT STD_LOGIC;
        hi_in                          : IN    STD_LOGIC_VECTOR(7  DOWNTO 0);
        hi_out                         : OUT   STD_LOGIC_VECTOR(1  DOWNTO 0);
        hi_inout                       : INOUT STD_LOGIC_VECTOR(15 DOWNTO 0);

        -- ====================================================================================
        -- END of OPAL KELLY INTERFACE
        -- ====================================================================================
        
        -- ====================================================================================
        -- BEGIN of RRQ
        -- ====================================================================================
    
        RESET                          : OUT   STD_LOGIC;
        DAC_VALUE                      : OUT   STD_LOGIC_VECTOR(11  DOWNTO 0);
        
        COUNTS_A                       : IN    STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_B                       : IN    STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_C                       : IN    STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_D                       : IN    STD_LOGIC_VECTOR(31  DOWNTO 0)
        
    );
end OK_INTERFACE;

architecture Behavioral of OK_INTERFACE is

    component okHost is
        port(
            hi_in    : IN    STD_LOGIC_VECTOR( 7 DOWNTO 0);
            hi_out   : OUT   STD_LOGIC_VECTOR( 1 DOWNTO 0);
            hi_inout : INOUT STD_LOGIC_VECTOR(15 DOWNTO 0);
            hi_aa    : INOUT STD_LOGIC;

            ti_clk   : OUT   STD_LOGIC;
            ok1      : OUT   STD_LOGIC_VECTOR(30 DOWNTO 0);
            ok2      : IN    STD_LOGIC_VECTOR(16 DOWNTO 0)
        );
    end component okHost;
    
    attribute box_type: string;
    
    component okTriggerIn is
        port(
            ok1        : IN  STD_LOGIC_VECTOR(30 downto 0 );
            ep_addr    : IN  STD_LOGIC_VECTOR( 7 downto 0 );
            ep_clk     : IN  STD_LOGIC;
            ep_trigger : OUT STD_LOGIC_VECTOR(15 downto 0 )
        );
    end component okTriggerIn;
    attribute box_type of okTriggerIn : component is "black_box";
    
    component okWireIn port (
        ok1        : in std_logic_vector(30 downto 0);
        ep_addr    : in std_logic_vector(7 downto 0);
        ep_dataout : out std_logic_vector(15 downto 0));
    end component;
    attribute box_type of okWireIn : component is "black_box";
    
    component okWireOut port (
        ok1       : in std_logic_vector(30 downto 0);
        ok2       : out std_logic_vector(16 downto 0);
        ep_addr   : in std_logic_vector(7 downto 0);
        ep_datain : in std_logic_vector(15 downto 0));
    end component;
    attribute box_type of okWireOut : component is "black_box";
    
    component okWireOR
    generic (N : integer := 2);
    port (
        ok2   : out std_logic_vector(16 downto 0);
        ok2s  : in std_logic_vector(N*17-1 downto 0));
    end component;
    
    signal ok1    : std_logic_vector(30  downto 0);
    signal ok2    : std_logic_vector(16  downto 0);
    signal ok2s   : std_logic_vector(N*17-1 downto 0);
    signal ti_clk : std_logic := '0';
    
    signal TRIGGER_VECTOR : std_logic_vector(15 downto 0);
    
    signal wireIn00Data   : std_logic_vector(15 downto 0);

begin

    okHI      : okHost 
        port map(hi_in => hi_in, hi_out => hi_out, hi_inout => hi_inout, hi_aa => hi_aa, ti_clk => ti_clk, ok1 => ok1, ok2 => ok2);
        
    okWO      : okWireOR     
        generic map(N)
        port map(ok2, ok2s);
                     
    -- PARAMETERS   
    --=========================================
    

    --=========================================

    -- INPUT
    --=========================================
    wireIn00        : okWireIn
        port map(ok1, x"00", wireIn00Data);
    DAC_VALUE <= wireIn00Data(11 downto 0);

    trigIn40        : okTriggerIn 
        port map(ok1, x"40", LOCAL_CLOCK, TRIGGER_VECTOR);
    RESET <= TRIGGER_VECTOR(0);


    --=========================================

    -- OUTPUTS
    --=========================================
    wireOutCheck20 : okWireOut 
        port map(ok1, ok2s( 1*17-1 downto ( 1-1)*17), x"20", COUNTS_A(15 downto  0));
        
    wireOutCheck21 : okWireOut
        port map(ok1, ok2s( 2*17-1 downto ( 2-1)*17), x"21", COUNTS_A(31 downto 16));

    wireOutCheck22 : okWireOut 
        port map(ok1, ok2s( 3*17-1 downto ( 3-1)*17), x"22", COUNTS_B(15 downto  0));
        
    wireOutCheck23 : okWireOut
        port map(ok1, ok2s( 4*17-1 downto ( 4-1)*17), x"23", COUNTS_B(31 downto 16));

    wireOutCheck24 : okWireOut 
        port map(ok1, ok2s( 5*17-1 downto ( 5-1)*17), x"24", COUNTS_C(15 downto  0));
        
    wireOutCheck25 : okWireOut
        port map(ok1, ok2s( 6*17-1 downto ( 6-1)*17), x"25", COUNTS_C(31 downto 16));

    wireOutCheck26 : okWireOut 
        port map(ok1, ok2s( 7*17-1 downto ( 7-1)*17), x"26", COUNTS_D(15 downto  0));
        
    wireOutCheck27 : okWireOut
        port map(ok1, ok2s( 8*17-1 downto ( 8-1)*17), x"27", COUNTS_D(31 downto 16));

    --=========================================

end Behavioral;