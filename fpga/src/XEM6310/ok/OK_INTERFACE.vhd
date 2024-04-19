----------------------------------------------------------------------------------
-- Company:        CETUC - Optoelectronics Laboratory
-- Engineer:       Felipe Calliari
-- Create Date:    12:49:50 02/28/2020 
-- Module Name:    OK_INTERFACE - Behavioral 
-- Target Devices: XEM6310
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.MATH_REAL.ALL;

use WORK.std_definitions.ALL;

entity OK_INTERFACE is
    generic(
        N                              : natural -- okEHx
    );
    port(
        LOCAL_CLOCK                    : IN    STD_LOGIC;
        
        -- ====================================================================================
        -- BEGIN of OPAL KELLY INTERFACE
        -- ====================================================================================
        
        okUH                           : IN    STD_LOGIC_VECTOR(4 DOWNTO 0);
        okHU                           : OUT   STD_LOGIC_VECTOR(2 DOWNTO 0);
        okUHU                          : INOUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        okAA                           : INOUT STD_LOGIC;
        
        HOST_CLOCK                     : OUT   STD_LOGIC;
        
        -- ====================================================================================
        -- END of OPAL KELLY INTERFACE
        -- ====================================================================================
        
        -- ====================================================================================
        -- BEGIN of RRQ
        -- ====================================================================================

        RESET                          : OUT   STD_LOGIC;
        DAC_CTRL                       : OUT   STD_LOGIC_VECTOR( 7  DOWNTO 0); -- from wire in
        DAC_VALUE_HIGH                 : OUT   STD_LOGIC_VECTOR(11  DOWNTO 0); -- from wire in
        DAC_VALUE_LOW                  : OUT   STD_LOGIC_VECTOR(11  DOWNTO 0); -- from wire in
        
        COUNTS_A                       : IN    STD_LOGIC_VECTOR(31  DOWNTO 0); -- to   wire out
        COUNTS_B                       : IN    STD_LOGIC_VECTOR(31  DOWNTO 0); -- to   wire out
        COUNTS_C                       : IN    STD_LOGIC_VECTOR(31  DOWNTO 0); -- to   wire out
        COUNTS_D                       : IN    STD_LOGIC_VECTOR(31  DOWNTO 0)  -- to   wire out
    );
end OK_INTERFACE;

architecture Behavioral of OK_INTERFACE is
    
    --==========
    -- Opal Kelly
    --==========
    attribute box_type: string;
    
    component okHost
        port (
            okUH   : in    std_logic_vector(4 downto 0);
            okHU   : out   std_logic_vector(2 downto 0);
            okUHU  : inout std_logic_vector(31 downto 0);
            okAA   : inout std_logic;
            okClk  : out   std_logic;
            okHE   : out   std_logic_vector(112 downto 0);
            okEH   : in    std_logic_vector(64 downto 0)
        );
    end component;

    component okCoreHarness 
        port (
            okHC   : in    std_logic_vector(38 downto 0);
            okCH   : out   std_logic_vector(37 downto 0);
            okHE   : out   std_logic_vector(112 downto 0);
            okEH   : in    std_logic_vector(64 downto 0)
        );
    end component;
    attribute box_type of okCoreHarness : component is "black_box";

    component okWireIn
        port (
            okHE       : in  std_logic_vector(112 downto 0);
            ep_addr    : in  std_logic_vector(7 downto 0);
            ep_dataout : out std_logic_vector(31 downto 0)
        );
    end component;
    attribute box_type of okWireIn : component is "black_box";

    component okWireOut
        port (
            okHE       : in  std_logic_vector(112 downto 0);
            okEH       : out std_logic_vector(64 downto 0);
            ep_addr    : in  std_logic_vector(7 downto 0);
            ep_datain  : in  std_logic_vector(31 downto 0)
        );
    end component;
    attribute box_type of okWireOut : component is "black_box";

    component okTriggerIn
        port (
            okHE       : in  std_logic_vector(112 downto 0);
            ep_addr    : in  std_logic_vector(7 downto 0);
            ep_clk     : in  std_logic;
            ep_trigger : out std_logic_vector(31 downto 0)
        );
    end component;
    attribute box_type of okTriggerIn : component is "black_box";

    component okTriggerOut
        port (
            okHE       : in  std_logic_vector(112 downto 0);
            okEH       : out std_logic_vector(64 downto 0);
            ep_addr    : in  std_logic_vector(7 downto 0);
            ep_clk     : in  std_logic;
            ep_trigger : in  std_logic_vector(31 downto 0)
        );
    end component;
    attribute box_type of okTriggerOut : component is "black_box";

    component okPipeIn
        port (
            okHE       : in  std_logic_vector(112 downto 0);
            okEH       : out std_logic_vector(64 downto 0);
            ep_addr    : in  std_logic_vector(7 downto 0);
            ep_write   : out std_logic;
            ep_dataout : out std_logic_vector(31 downto 0)
        );
    end component;
    attribute box_type of okPipeIn : component is "black_box";

    component okPipeOut
        port (
            okHE       : in  std_logic_vector(112 downto 0);
            okEH       : out std_logic_vector(64 downto 0);
            ep_addr    : in  std_logic_vector(7 downto 0);
            ep_read    : out std_logic;
            ep_datain  : in  std_logic_vector(31 downto 0)
        );
    end component;
    attribute box_type of okPipeOut : component is "black_box";

    component okBTPipeIn
        port (
            okHE           : in  std_logic_vector(112 downto 0);
            okEH           : out std_logic_vector(64 downto 0);
            ep_addr        : in  std_logic_vector(7 downto 0);
            ep_write       : out std_logic;
            ep_blockstrobe : out std_logic;
            ep_dataout     : out std_logic_vector(31 downto 0);
            ep_ready       : in  std_logic
        );
    end component;
    attribute box_type of okBTPipeIn : component is "black_box";

    component okBTPipeOut
        port (
            okHE           : in  std_logic_vector(112 downto 0);
            okEH           : out std_logic_vector(64 downto 0);
            ep_addr        : in  std_logic_vector(7 downto 0);
            ep_read        : out std_logic;
            ep_blockstrobe : out std_logic;
            ep_datain      : in  std_logic_vector(31 downto 0);
            ep_ready       : in  std_logic
        );
    end component;
    attribute box_type of okBTPipeOut : component is "black_box";
    
    component okRegisterBridge
        port (
            okHE           : in  std_logic_vector(112 downto 0);
            okEH           : out std_logic_vector(64 downto 0);
            ep_address     : out std_logic_vector(31 downto 0);
            ep_write       : out std_logic;
            ep_dataout     : out std_logic_vector(31 downto 0);
            ep_read        : out std_logic;
            ep_datain      : in  std_logic_vector(31 downto 0)
        );
    end component;
    attribute box_type of okRegisterBridge : component is "black_box";

    component okWireOR
        generic (N : integer := 1);
        port (
            okEH   : out std_logic_vector(64 downto 0);
            okEHx  : in  std_logic_vector(N*65-1 downto 0)
        );
    end component;

    --signal okClk                      : std_logic := '0'; -> connect directly to the output HOST_CLOCK
    signal okHE                       : std_logic_vector(112    downto      0) := (others => '0');
    signal okEH                       : std_logic_vector(64     downto      0) := (others => '0');
    signal okEHx                      : std_logic_vector(N*65-1 downto      0) := (others => '0');
    --==========

    --==========
    -- User Data
    --==========
    -- (0x00 - 0x1F) WireIn
    signal ep00wire                   : std_logic_vector(31     downto      0) := (others => '0');

    -- (0x20 - 0x3F) WireOut
    signal ep20wire                   : std_logic_vector(31     downto      0) := (others => '0');
    signal ep21wire                   : std_logic_vector(31     downto      0) := (others => '0');
    signal ep22wire                   : std_logic_vector(31     downto      0) := (others => '0');
    signal ep23wire                   : std_logic_vector(31     downto      0) := (others => '0');
    
    -- (0x40 - 0x5F) TriggerIn
    signal ep40trig                   : std_logic_vector(31     downto      0) := (others => '0');
    
    -- (0x60 - 0x7F) TriggerOut
--    signal ep60trig                   : std_logic_vector(31     downto      0) := (others => '0');
    
    -- (0x80 - 0x9F) BTPipeIn
--    signal ep80write                  : std_logic := '0';
--    signal ep80data                   : std_logic_vector(31     downto      0) := (others => '0');
    
    -- (0xA0 - 0xBF) BTPipeOut
--    signal epA0read                   : std_logic := '0';
--    signal epA0data                   : std_logic_vector(31     downto      0) := (others => '0');

    --==========

begin

    --==========
    -- okHost
    --==========
    OPALKELLY_HOST : okHost
        port map (
            okUH       => okUH, 
            okHU       => okHU, 
            okUHU      => okUHU, 
            okAA       => okAA,
            okClk      => HOST_CLOCK, 
            okHE       => okHE, 
            okEH       => okEH
        );

    --==========
    -- okWireOR
    --==========
    okWO : okWireOR
        generic map (
            N          => N
        )
        port map (
            okEH       => okEH,
            okEHx      => okEHx
        );
    
    --==========
    -- WireIn
    -- 0x00 - 0x1F
    --==========
    ep00 : okWireIn
        port map (
            okHE       => okHE,
            ep_addr    => x"00",
            ep_dataout => ep00wire
        );
    DAC_CTRL       <= ep00wire(31 downto 24); --  8
    DAC_VALUE_HIGH <= ep00wire(23 downto 12); -- 12
    DAC_VALUE_LOW  <= ep00wire(11 downto  0); -- 12
    
    --==========
    -- WireOut
    -- 0x20 - 0x3F
    --==========
    ep20 : okWireOut
        port map(
            okHE      => okHE,
            okEH      => okEHx( 1*65-1 downto (1-1)*65 ),
            ep_addr   => x"20",
            ep_datain => ep20wire
        );
    ep20wire <= COUNTS_A;
    
    ep21 : okWireOut
        port map(
            okHE      => okHE,
            okEH      => okEHx( 2*65-1 downto (2-1)*65 ),
            ep_addr   => x"21",
            ep_datain => ep21wire
        );
    ep21wire <= COUNTS_B;

    ep22 : okWireOut
        port map(
            okHE      => okHE,
            okEH      => okEHx( 3*65-1 downto (3-1)*65 ),
            ep_addr   => x"22",
            ep_datain => ep22wire
        );
    ep22wire <= COUNTS_C;

    ep23 : okWireOut
        port map(
            okHE      => okHE,
            okEH      => okEHx( 4*65-1 downto (4-1)*65 ),
            ep_addr   => x"23",
            ep_datain => ep23wire
        );
    ep23wire <= COUNTS_D;
    --------------------------------------------------


    --==========
    -- TriggerIn
    -- 0x40 - 0x5F
    --==========
     ep40 : okTriggerIn
        port map(
            okHE       => okHE,
            ep_addr    => x"40",
            ep_clk     => LOCAL_CLOCK,
            ep_trigger => ep40trig
        );
    RESET                    <= ep40trig(0);
    
    --==========
    -- TriggerOut
    -- 0x60 - 0x7F
    --==========
--    ep60 : okTriggerOut
--        port map(
--            okHE       => okHE,
--            okEH       => okEHx(10*65-1 downto (10-1)*65 ),
--            ep_addr    => x"60",
--            ep_clk     => LOCAL_CLOCK,
--            ep_trigger => ep60trig
--        );
--    ep60trig(0)              <= RUNNING;
--    ep60trig(1)              <= FINISHED;
--    ep60trig(2)              <= FIFO_OUT_HAS_DATA;
--    ep60trig(3)              <= FIFO_OUT_EMPTY;
    
    --==========
    -- PipeIn
    -- 0x80 - 0x9F
    --==========
--    op80 : okPipeIn
--        port map(
--            okHE       => okHE,
--            okEH       => okEHx(11*65-1 downto (11-1)*65 ),
--            ep_addr    => x"80",
--            ep_write   => ep80write,
--            ep_dataout => ep80data
--        );
--    FIFO_IN_WRITE            <= ep80write;
--    FIFO_IN_DATA             <= ep80data;
    
    --FIFO_IN_DATA             <= x"0102_0304";
    --Python received             \x04\x03\x02\x00

    --==========
    -- PipeOut
    -- 0xA0 - 0xBF
    --==========
--    epA0 : okPipeOut
--        port map(
--            okHE      => okHE,
--            okEH      => okEHx(12*65-1 downto (12-1)*65 ),
--            ep_addr   => x"A0", 
--            ep_read   => epA0read,
--            ep_datain => epA0data
--        );
--    FIFO_OUT_READ_EN         <= epA0read;
--    epA0data                 <= FIFO_OUT_DATA;
    
    --epA0data                 <= FIFO_OUT_DATA(7 downto 0) & FIFO_OUT_DATA(15 downto 8) & FIFO_OUT_DATA(23 downto 16) & FIFO_OUT_DATA(31 downto 24);
    --epA0data                 <= x"0102_0304";
    --Python received               0403 0201

end Behavioral;
