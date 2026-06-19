-- (C) 2001-2026 Altera Corporation. All rights reserved.
-- Your use of Altera Corporation's design tools, logic functions and other 
-- software and tools, and its AMPP partner logic functions, and any output 
-- files from any of the foregoing (including device programming or simulation 
-- files), and any associated documentation or information are expressly subject 
-- to the terms and conditions of the Altera Program License Subscription 
-- Agreement, Altera IP License Agreement, or other applicable 
-- license agreement, including, without limitation, that your use is for the 
-- sole purpose of programming logic devices manufactured by Altera and sold by 
-- Altera or its authorized distributors.  Please refer to the applicable 
-- agreement for further details.


library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity counter_1ms is
GENERIC
	(
		BITRATE	: std_logic_vector(19 downto 0) :=	X"186A0"  --(100000)
	);
port
	(
	RefClock		: in	std_logic;
	reset			: in	std_logic;
	count_1ms		: buffer std_logic_vector(31 downto 0)
	);
end;

architecture rtl of counter_1ms is

signal count_words	:std_logic_vector(33 downto 0);


begin

	process(RefClock,reset)
	begin
		if reset = '1' then
			count_1ms <= (OTHERS => '0');
			count_words <= (OTHERS => '0');
		elsif rising_edge(RefClock) then
			if count_words = (BITRATE-1) then 
			
				count_words <= (OTHERS => '0');
				count_1ms <= count_1ms + 1;
			else
				count_words <= count_words + 1;
			end if;
		end if;
	end process;
									
		
end;
-- pragma questa_oem_00 "0OSedAR8x9p8VOQo9JtrNxG24j6qBMiyv0TlnURUNUtCRljRWzCH6lAF9cogo8KPX9rPesO1GkJrpNK2w1QK1cAwnN7SLLkF5M0TuLedOEscuhA8tUt3P4g33Ae8gEf3wn4EWt0FztEkCix8dpW83V7JeumBEqm/8Fd1ZWdyLrMPh1iJQiOs5sLZkVKQHjxg/bJvClVcKlHp46u4uLW6e8GI7zTM4PmlhGpnSUIaCaAHh6buhZq2N6JVjrd4e8tAaqCoQp/Y6hFFFC1wsd1pLDnBCiZNJ9z0RnywhtTdNgI/STUc8sCnaX4Q1ZESgjVAdVTX47mqw/L5IoP0BdwxVsdsJS2EI6x397pZyFzYtd8GmiRiPneHQj098HocenXsJ4QhX61ViwBOvtyDQkn8b5jV/SXcjNShWIkLeb2XDWHrNO3boiSDLXghfXTggCoBFclcT00jAUDVLRdPFLFTu5HndNANYPDwrszba+rLj5Bb6aXlKURebpBIbCXLfVlcAsMpVQItUDxm/EEFRwaIeLv9Cn0Bp6xM2DCJF4zCfEsJqkyU5HU0qFcGcqjjaofhQed87TU6AWHmC9Eq9wE85A31xsIDxIXW5sc/VauXC9OVMhFQGp2b51REkPUJq013Y/e92gflOiW4OfUlsvFZGtDfKBJGdac+313VI6oY+sG3413r1FYmm8yFGA20URhhl0Bqz8AzBIVmEbuHnbsejNd0vnq2VhAu3Ksp2Lqa2A/uRwHCbiU+1QVK19KvKll0Y6xIXO+tQMOUfKKqNAe0c/rMF2kV/MekLNGbzLu5RdOK4+qVzQOgI6UAlG9iJXk/1Pq/Ih9bFCMczfFRECAT+pCc1/X6aufqdiIqw8JtMSo/iEtu07luVP2JMaMda/DOVHO9N7ICWrXnaD12Xxxa2Lq2g7Z9u4gMzXuSaDNwIuQ0n5zOMWTxW2N9lMBDJck1tKpcJRIsnmQ7R6pwy8RBnVCbYo3ZwMeEMEDQjeXptcGApQHiYHNtT1BQCdUVcXCP"