	component systemclk_f_0 is
		port (
			out_systempll_synthlock_0 : out std_logic;        -- out_systempll_synthlock
			out_systempll_clk_0       : out std_logic;        -- clk
			out_refclk_fgt_0          : out std_logic;        -- clk
			in_refclk_fgt_0           : in  std_logic := 'X'; -- in_refclk_fgt_0
			disable_refclk_monitor_0  : in  std_logic := 'X'  -- disable_refclk_monitor_0
		);
	end component systemclk_f_0;

	u0 : component systemclk_f_0
		port map (
			out_systempll_synthlock_0 => CONNECTED_TO_out_systempll_synthlock_0, -- out_systempll_synthlock_0.out_systempll_synthlock
			out_systempll_clk_0       => CONNECTED_TO_out_systempll_clk_0,       --       out_systempll_clk_0.clk
			out_refclk_fgt_0          => CONNECTED_TO_out_refclk_fgt_0,          --          out_refclk_fgt_0.clk
			in_refclk_fgt_0           => CONNECTED_TO_in_refclk_fgt_0,           --                refclk_fgt.in_refclk_fgt_0
			disable_refclk_monitor_0  => CONNECTED_TO_disable_refclk_monitor_0   --  disable_refclk_monitor_0.disable_refclk_monitor_0
		);

