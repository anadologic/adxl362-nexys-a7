library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity adxl362_top is
generic (
c_clkfreq   : integer := 100_000_000;
c_baudrate  : integer := 115_200;
c_sclkfreq  : integer := 1_000_000;
c_cpol      : std_logic := '0';
c_cpha      : std_logic := '0'
);
port (
clk     : in  std_logic;
rstn    : in  std_logic;
rx_i    : in  std_logic;
tx_o    : out std_logic;
cs_o    : out std_logic;
sclk_o  : out std_logic;
mosi_o  : out std_logic;
miso_i  : in  std_logic
);
end adxl362_top;

architecture Behavioral of adxl362_top is

signal start_acc : std_logic := '0';
signal stop_acc  : std_logic := '0';
signal accx      : std_logic_vector(7 downto 0) := (others => '0');
signal accy      : std_logic_vector(7 downto 0) := (others => '0');
signal accz      : std_logic_vector(7 downto 0) := (others => '0');
signal acc_valid : std_logic := '0';

begin

command_read_i : entity work.command_read
generic map (
c_clkfreq  => c_clkfreq,
c_baudrate => c_baudrate
)
port map (
clk         => clk,
rstn        => rstn,
rx_i        => rx_i,
start_acc_o => start_acc,
stop_acc_o  => stop_acc
);

adxl362_wrapper_i : entity work.adxl362_wrapper
generic map (
c_clkfreq  => c_clkfreq,
c_sclkfreq => c_sclkfreq,
c_cpol     => c_cpol,
c_cpha     => c_cpha
)
port map (
clk         => clk,
rstn        => rstn,
start_acc_i => start_acc,
stop_acc_i  => stop_acc,
accx_o      => accx,
accy_o      => accy,
accz_o      => accz,
acc_valid_o => acc_valid,
cs_o        => cs_o,
sclk_o      => sclk_o,
mosi_o      => mosi_o,
miso_i      => miso_i
);

data_xmit_i : entity work.data_xmit
generic map (
c_clkfreq  => c_clkfreq,
c_baudrate => c_baudrate
)
port map (
clk         => clk,
rstn        => rstn,
tx_o        => tx_o,
accx_i      => accx,
accy_i      => accy,
accz_i      => accz,
acc_valid_i => acc_valid
);

end Behavioral;
