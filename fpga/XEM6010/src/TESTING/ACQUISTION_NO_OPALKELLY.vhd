----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
--               Gustavo Castro do Amaral
-- Create Date:    15:26:46 12/17/2015 
-- Module Name:    ANIT_DIP_ACQUISITION_TM - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity ACQUISITION_NO_OPALKELLY is
	port(
		LOCAL_CLOCK : IN    STD_LOGIC;
		RESET       : IN  STD_LOGIC;
			
		PULSE_A     : IN    STD_LOGIC;
		PULSE_B     : IN    STD_LOGIC;
		PULSE_C     : IN    STD_LOGIC;
		PULSE_D     : IN    STD_LOGIC;
		
		TAU_A			 : IN  STD_LOGIC_VECTOR(15  downto 0);
		DELTA_T_A    : IN  STD_LOGIC_VECTOR(15  downto 0);
		
		TAU_B			 : IN  STD_LOGIC_VECTOR(15  downto 0);
		DELTA_T_B    : IN  STD_LOGIC_VECTOR(15  downto 0);
		
		TAU_C			 : IN  STD_LOGIC_VECTOR(15  downto 0);
		DELTA_T_C    : IN  STD_LOGIC_VECTOR(15  downto 0);
		
		TAU_D			 : IN  STD_LOGIC_VECTOR(15  downto 0);
		DELTA_T_D    : IN  STD_LOGIC_VECTOR(15  downto 0);
		
		COUNTS_A     : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_B     : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_C     : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_D     : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_AB    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_AC    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_AD    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_BC    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_BD    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_CD    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_ABC   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_ABD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_ACD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_BCD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_ABCD  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0)
	);
end ACQUISITION_NO_OPALKELLY;

architecture Behavioral of ACQUISITION_NO_OPALKELLY is

	component ACQUISITION_UNIT is
		generic(
				N              : integer := 4
			);
		port(
			LOCAL_CLOCK  : IN  STD_LOGIC; 
			RESET        : IN  STD_LOGIC;
				
			INPUT_PULSES : IN  STD_LOGIC_VECTOR(N-1 downto 0);
			
			TAU_A			 : IN  STD_LOGIC_VECTOR(15  downto 0);
			DELTA_T_A    : IN  STD_LOGIC_VECTOR(15  downto 0);
			
			TAU_B			 : IN  STD_LOGIC_VECTOR(15  downto 0);
			DELTA_T_B    : IN  STD_LOGIC_VECTOR(15  downto 0);
			
			TAU_C			 : IN  STD_LOGIC_VECTOR(15  downto 0);
			DELTA_T_C    : IN  STD_LOGIC_VECTOR(15  downto 0);
			
			TAU_D			 : IN  STD_LOGIC_VECTOR(15  downto 0);
			DELTA_T_D    : IN  STD_LOGIC_VECTOR(15  downto 0);
			
			COUNTS_A     : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_B     : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_C     : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_D     : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_AB    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_AC    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_AD    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_BC    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_BD    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_CD    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_ABC   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_ABD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_ACD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_BCD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_ABCD  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0)
		);
	end component;
	
	signal INPUT_PULSES : std_logic_vector(3  downto 0) := (others => '0');
	
begin
	
	INPUT_PULSES(0) <= PULSE_A;
	INPUT_PULSES(1) <= PULSE_B;
	INPUT_PULSES(2) <= PULSE_C;
	INPUT_PULSES(3) <= PULSE_D;

	ACQ : ACQUISITION_UNIT
		generic map(
				N => 4
			)
		port map(
			LOCAL_CLOCK  => LOCAL_CLOCK, 
			RESET        => RESET,       
				          	
			INPUT_PULSES => INPUT_PULSES,
			             
			TAU_A			 => TAU_A,			
			DELTA_T_A    => DELTA_T_A,   
			TAU_B			 => TAU_B,			
			DELTA_T_B    => DELTA_T_B,   
			TAU_C			 => TAU_C,			
			DELTA_T_C    => DELTA_T_C,   
			TAU_D			 => TAU_D,			
			DELTA_T_D    => DELTA_T_D,  
			             
			COUNTS_A     => COUNTS_A,   
			COUNTS_B     => COUNTS_B,   
			COUNTS_C     => COUNTS_C,   
			COUNTS_D     => COUNTS_D,   
			COUNTS_AB    => COUNTS_AB,  
			COUNTS_AC    => COUNTS_AC,  
			COUNTS_AD    => COUNTS_AD,  
			COUNTS_BC    => COUNTS_BC,  
			COUNTS_BD    => COUNTS_BD,  
			COUNTS_CD    => COUNTS_CD,  
			COUNTS_ABC   => COUNTS_ABC, 
			COUNTS_ABD   => COUNTS_ABD, 
			COUNTS_ACD   => COUNTS_ACD, 
			COUNTS_BCD   => COUNTS_BCD, 
			COUNTS_ABCD  => COUNTS_ABCD
		);

end Behavioral;