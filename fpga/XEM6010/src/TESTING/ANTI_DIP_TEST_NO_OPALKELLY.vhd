----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
--               Gustavo Castro do Amaral
-- Create Date:    18:09:04 02/01/2016
-- Module Name:    ANTI_DIP_TEST_NO_OPALKELLY - Behavioral
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity ANTI_DIP_TEST_NO_OPALKELLY is
	port(
		LOCAL_CLOCK : IN  STD_LOGIC;
		RESET       : IN  STD_LOGIC;
				
		PULSE_A_DEBUG : OUT STD_LOGIC;
		PULSE_B_DEBUG : OUT STD_LOGIC;
		PULSE_C_DEBUG : OUT STD_LOGIC;
		PULSE_D_DEBUG : OUT STD_LOGIC;
		
		TAU_A			: IN  STD_LOGIC_VECTOR(15  downto 0);
		DELTA_T_A   : IN  STD_LOGIC_VECTOR(15  downto 0);
		
		TAU_B			: IN  STD_LOGIC_VECTOR(15  downto 0);
		DELTA_T_B   : IN  STD_LOGIC_VECTOR(15  downto 0);
		
		TAU_C			: IN  STD_LOGIC_VECTOR(15  downto 0);
		DELTA_T_C   : IN  STD_LOGIC_VECTOR(15  downto 0);
		
		TAU_D			: IN  STD_LOGIC_VECTOR(15  downto 0);
		DELTA_T_D   : IN  STD_LOGIC_VECTOR(15  downto 0);
		
		COUNTS_A    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_B    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_C    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_D    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_AB   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_AC   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_AD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_BC   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_BD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_CD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_ABC  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_ABD  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_ACD  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_BCD  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
		COUNTS_ABCD : OUT STD_LOGIC_VECTOR(15  DOWNTO 0)
	);
end ANTI_DIP_TEST_NO_OPALKELLY;

architecture Behavioral of ANTI_DIP_TEST_NO_OPALKELLY is

	component ACQUISITION_TESTING_UNIT is
		port(
			LOCAL_CLOCK : IN  STD_LOGIC;
			
			PULSE_A     : OUT STD_LOGIC;
			PULSE_B     : OUT STD_LOGIC;
			PULSE_C     : OUT STD_LOGIC;
			PULSE_D     : OUT STD_LOGIC
		);
	end component;
	
	component ACQUISITION_NO_OPALKELLY is
		port(
			LOCAL_CLOCK : IN    STD_LOGIC;
			RESET       : IN  STD_LOGIC;
				
			PULSE_A     : IN    STD_LOGIC;
			PULSE_B     : IN    STD_LOGIC;
			PULSE_C     : IN    STD_LOGIC;
			PULSE_D     : IN    STD_LOGIC;
			
			TAU_A			: IN  STD_LOGIC_VECTOR(15  downto 0);
			DELTA_T_A   : IN  STD_LOGIC_VECTOR(15  downto 0);
			
			TAU_B			: IN  STD_LOGIC_VECTOR(15  downto 0);
			DELTA_T_B   : IN  STD_LOGIC_VECTOR(15  downto 0);
			
			TAU_C			: IN  STD_LOGIC_VECTOR(15  downto 0);
			DELTA_T_C   : IN  STD_LOGIC_VECTOR(15  downto 0);
			
			TAU_D			: IN  STD_LOGIC_VECTOR(15  downto 0);
			DELTA_T_D   : IN  STD_LOGIC_VECTOR(15  downto 0);
			
			COUNTS_A    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_B    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_C    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_D    : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_AB   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_AC   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_AD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_BC   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_BD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_CD   : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_ABC  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_ABD  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_ACD  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_BCD  : OUT STD_LOGIC_VECTOR(15  DOWNTO 0);
			COUNTS_ABCD : OUT STD_LOGIC_VECTOR(15  DOWNTO 0)
		);
	end component;
	
	signal PULSE_A : std_logic := '0';
	signal PULSE_B : std_logic := '0';
	signal PULSE_C : std_logic := '0';
	signal PULSE_D : std_logic := '0';

begin

	A1 : ACQUISITION_TESTING_UNIT
	port map(
		LOCAL_CLOCK => LOCAL_CLOCK,
		               
		PULSE_A     => PULSE_A,    
		PULSE_B     => PULSE_B,    
		PULSE_C     => PULSE_C,    
		PULSE_D     => PULSE_D    
	);
	
	A2 : ACQUISITION_NO_OPALKELLY
	port map(
		LOCAL_CLOCK => LOCAL_CLOCK,
		RESET => RESET,
			            	
		PULSE_A     => PULSE_A,    
		PULSE_B     => PULSE_B,   
		PULSE_C     => PULSE_C,  
		PULSE_D     => PULSE_D,    
		               
		TAU_A			=> TAU_A,			
		DELTA_T_A   => DELTA_T_A,  
		               
		TAU_B			=> TAU_B,			
		DELTA_T_B   => DELTA_T_B,  
		               
		TAU_C			=> TAU_C,			
		DELTA_T_C   => DELTA_T_C,  
		               
		TAU_D			=> TAU_D,			
		DELTA_T_D   => DELTA_T_D,  
		               
		COUNTS_A    => COUNTS_A,   
		COUNTS_B    => COUNTS_B,   
		COUNTS_C    => COUNTS_C,   
		COUNTS_D    => COUNTS_D,   
		COUNTS_AB   => COUNTS_AB,  
		COUNTS_AC   => COUNTS_AC,  
		COUNTS_AD   => COUNTS_AD,  
		COUNTS_BC   => COUNTS_BC,  
		COUNTS_BD   => COUNTS_BD,  
		COUNTS_CD   => COUNTS_CD,  
		COUNTS_ABC  => COUNTS_ABC, 
		COUNTS_ABD  => COUNTS_ABD, 
		COUNTS_ACD  => COUNTS_ACD, 
		COUNTS_BCD  => COUNTS_BCD, 
		COUNTS_ABCD => COUNTS_ABCD
	);

	PULSE_A_DEBUG <= PULSE_A;
   PULSE_B_DEBUG <= PULSE_B;
   PULSE_C_DEBUG <= PULSE_C;
   PULSE_D_DEBUG <= PULSE_D;

end Behavioral;

