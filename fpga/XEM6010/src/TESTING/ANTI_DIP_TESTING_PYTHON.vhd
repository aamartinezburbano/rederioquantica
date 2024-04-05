----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    17:34:24 12/17/2015 
-- Design Name: 
-- Module Name:    ANTI_DIP_TESTING_PYTHON - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 
--
-- Dependencies: 
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity ANTI_DIP_TESTING_PYTHON is
	port(
		LOCAL_CLOCK : IN    STD_LOGIC;
		
		hi_muxsel   : OUT   STD_LOGIC;
		i2c_sda     : OUT   STD_LOGIC;
		i2c_scl     : OUT   STD_LOGIC;
		
		hi_in       : IN    STD_LOGIC_VECTOR(7  DOWNTO 0);
		hi_out      : OUT   STD_LOGIC_VECTOR(1  DOWNTO 0);
		hi_inout    : INOUT STD_LOGIC_VECTOR(15 DOWNTO 0)
	);
end ANTI_DIP_TESTING_PYTHON;

architecture Behavioral of ANTI_DIP_TESTING_PYTHON is

	component ANIT_DIP_ACQUISITION_TM is
		port(
			LOCAL_CLOCK : IN    STD_LOGIC;
				
			PULSE_A     : IN    STD_LOGIC;
			PULSE_B     : IN    STD_LOGIC;
			PULSE_C     : IN    STD_LOGIC;
			PULSE_D     : IN    STD_LOGIC;
			
			hi_muxsel   : OUT   STD_LOGIC;
			i2c_sda     : OUT   STD_LOGIC;
			i2c_scl     : OUT   STD_LOGIC;
			
			hi_in       : IN    STD_LOGIC_VECTOR(7  DOWNTO 0);
			hi_out      : OUT   STD_LOGIC_VECTOR(1  DOWNTO 0);
			hi_inout    : INOUT STD_LOGIC_VECTOR(15 DOWNTO 0)
		);
	end component;
	
	component ACQUISITION_TESTING_UNIT is
		port(
			LOCAL_CLOCK : IN  STD_LOGIC;
			
			PULSE_A     : OUT STD_LOGIC;
			PULSE_B     : OUT STD_LOGIC;
			PULSE_C     : OUT STD_LOGIC;
			PULSE_D     : OUT STD_LOGIC
		);
	end component;
	
	signal PULSE_A : std_logic := '0';
	signal PULSE_B : std_logic := '0';
	signal PULSE_C : std_logic := '0';
	signal PULSE_D : std_logic := '0';

begin

	UNIT : ANIT_DIP_ACQUISITION_TM
		port map(
			LOCAL_CLOCK => LOCAL_CLOCK,
				         	
			PULSE_A     => PULSE_A,    
			PULSE_B     => PULSE_B,    
			PULSE_C     => PULSE_C,    
			PULSE_D     => PULSE_D,    
			            
			hi_muxsel   => hi_muxsel,  
			i2c_sda     => i2c_sda,    
			i2c_scl     => i2c_scl,    
			            
			hi_in       => hi_in,      
			hi_out      => hi_out,     
			hi_inout    => hi_inout   
		);
	
	TEST : ACQUISITION_TESTING_UNIT
		port map(
			LOCAL_CLOCK => LOCAL_CLOCK,
			            
			PULSE_A     => PULSE_A,    
			PULSE_B     => PULSE_B,    
			PULSE_C     => PULSE_C,
			PULSE_D     => PULSE_D			
		);

end Behavioral;

