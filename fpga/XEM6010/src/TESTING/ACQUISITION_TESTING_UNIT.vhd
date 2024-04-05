----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
--               Gustavo Castro do Amaral
-- Create Date:    17:23:47 12/17/2015 
-- Module Name:    ACQUISITION_TESTING_UNIT - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity ACQUISITION_TESTING_UNIT is
	port(
		LOCAL_CLOCK : IN  STD_LOGIC;
		
		PULSE_A     : OUT STD_LOGIC;
		PULSE_B     : OUT STD_LOGIC;
		PULSE_C     : OUT STD_LOGIC;
		PULSE_D     : OUT STD_LOGIC
	);
end ACQUISITION_TESTING_UNIT;

architecture Behavioral of ACQUISITION_TESTING_UNIT is

	component TAU_AND_DELTAT_COUNTER is
		Port(
				LOCAL_CLOCK				: in  STD_LOGIC;
				PULSE_IN					: in  STD_LOGIC;
				TAU						: in  STD_LOGIC_VECTOR(15 downto 0);
				DELTA_T					: in  STD_LOGIC_VECTOR(15 downto 0);
				PULSE_OUT				: out STD_LOGIC
		);
	end component;

	signal KHZ_FLAG    : std_logic := '0';
	signal KHZ_COUNTER : std_logic_vector(15 downto 0) := (others => '0');
	
	signal PULSE_A_OR_NOT : std_logic := '0';

begin

	--====
	process(LOCAL_CLOCK)
	begin
		if(LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
			if(KHZ_FLAG = '1') then
				KHZ_COUNTER <= (others => '0');
			else
				KHZ_COUNTER <= KHZ_COUNTER + "1";
			end if;
		end if;
	end process;
	KHZ_FLAG <= '1' when KHZ_COUNTER = x"0040" else '0';
	--=====
	
	PULSE_A_GEN : TAU_AND_DELTAT_COUNTER
		port map(
			LOCAL_CLOCK	=> LOCAL_CLOCK,
			
			PULSE_IN		=> KHZ_FLAG,		
			
			TAU			=> x"0005",			
			DELTA_T		=> x"0004",		
			
			PULSE_OUT	=> PULSE_A_OR_NOT	
		);
		
	PULSE_A <= PULSE_A_OR_NOT AND '0';
		
	PULSE_B_GEN : TAU_AND_DELTAT_COUNTER
		port map(
			LOCAL_CLOCK	=> LOCAL_CLOCK,
			
			PULSE_IN		=> KHZ_FLAG,		
			
			TAU			=> x"000F",			
			DELTA_T		=> x"0004",		
			
			PULSE_OUT	=> PULSE_B	
		);
		
	PULSE_C_GEN : TAU_AND_DELTAT_COUNTER
		port map(
			LOCAL_CLOCK	=> LOCAL_CLOCK,
			
			PULSE_IN		=> KHZ_FLAG,		
			
			TAU			=> x"0019",			
			DELTA_T		=> x"0004",		
			
			PULSE_OUT	=> PULSE_C	
		);
		
	PULSE_D_GEN : TAU_AND_DELTAT_COUNTER
		port map(
			LOCAL_CLOCK	=> LOCAL_CLOCK,
			
			PULSE_IN		=> KHZ_FLAG,		
			
			TAU			=> x"0029",			
			DELTA_T		=> x"0004",		
			
			PULSE_OUT	=> PULSE_D	
		);


end Behavioral;

