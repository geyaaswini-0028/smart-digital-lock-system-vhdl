library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity smart_digital_lock_tb is
end smart_digital_lock_tb;

architecture Behavioral of smart_digital_lock_tb is

    signal clk          : STD_LOGIC := '0';
    signal reset        : STD_LOGIC := '0';
    signal master_reset : STD_LOGIC := '0';

    signal key_in       : STD_LOGIC_VECTOR(3 downto 0);
    signal enter        : STD_LOGIC := '0';

    signal unlock_led   : STD_LOGIC;
    signal alarm_led    : STD_LOGIC;

    signal seg_display  : STD_LOGIC_VECTOR(6 downto 0);

begin

    uut : entity work.smart_digital_lock
    port map(
        clk => clk,
        reset => reset,
        master_reset => master_reset,
        key_in => key_in,
        enter => enter,
        unlock_led => unlock_led,
        alarm_led => alarm_led,
        seg_display => seg_display
    );

    clk <= not clk after 10 ns;

    process
    begin

        reset <= '1';
        wait for 20 ns;
        reset <= '0';

        -- Correct Password: 1 2 3 4

        key_in <= "0001";
        enter <= '1';
        wait for 20 ns;
        enter <= '0';

        wait for 20 ns;

        key_in <= "0010";
        enter <= '1';
        wait for 20 ns;
        enter <= '0';

        wait for 20 ns;

        key_in <= "0011";
        enter <= '1';
        wait for 20 ns;
        enter <= '0';

        wait for 20 ns;

        key_in <= "0100";
        enter <= '1';
        wait for 20 ns;
        enter <= '0';

        wait for 200 ns;

        wait;

    end process;

end Behavioral;
