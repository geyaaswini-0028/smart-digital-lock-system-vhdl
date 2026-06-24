library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity smart_digital_lock is
    Port (
        clk          : in  STD_LOGIC;
        reset        : in  STD_LOGIC;
        master_reset : in  STD_LOGIC;

        key_in       : in  STD_LOGIC_VECTOR(3 downto 0);
        enter        : in  STD_LOGIC;

        unlock_led   : out STD_LOGIC;
        alarm_led    : out STD_LOGIC;

        seg_display  : out STD_LOGIC_VECTOR(6 downto 0)
    );
end smart_digital_lock;

architecture Behavioral of smart_digital_lock is

    type state_type is (
        IDLE,
        DIGIT1,
        DIGIT2,
        DIGIT3,
        DIGIT4,
        VERIFY,
        UNLOCK,
        ALARM
    );

    signal state : state_type := IDLE;

    constant PASSWORD : STD_LOGIC_VECTOR(15 downto 0)
                     := "0001001000110100";
    -- Password = 1 2 3 4

    signal entered_pass : STD_LOGIC_VECTOR(15 downto 0)
                        := (others => '0');

    signal attempts : INTEGER range 0 to 3 := 0;

begin

    process(clk, reset, master_reset)
    begin

        if reset='1' or master_reset='1' then

            state <= IDLE;
            entered_pass <= (others => '0');
            attempts <= 0;

        elsif rising_edge(clk) then

            case state is

                when IDLE =>
                    if enter='1' then
                        entered_pass(15 downto 12) <= key_in;
                        state <= DIGIT1;
                    end if;

                when DIGIT1 =>
                    if enter='1' then
                        entered_pass(11 downto 8) <= key_in;
                        state <= DIGIT2;
                    end if;

                when DIGIT2 =>
                    if enter='1' then
                        entered_pass(7 downto 4) <= key_in;
                        state <= DIGIT3;
                    end if;

                when DIGIT3 =>
                    if enter='1' then
                        entered_pass(3 downto 0) <= key_in;
                        state <= VERIFY;
                    end if;

                when VERIFY =>

                    if entered_pass = PASSWORD then
                        state <= UNLOCK;
                        attempts <= 0;
                    else

                        if attempts = 2 then
                            state <= ALARM;
                            attempts <= 3;
                        else
                            attempts <= attempts + 1;
                            state <= IDLE;
                        end if;

                    end if;

                when UNLOCK =>
                    if enter='1' then
                        state <= IDLE;
                    end if;

                when ALARM =>
                    if master_reset='1' then
                        state <= IDLE;
                        attempts <= 0;
                    end if;

                when others =>
                    state <= IDLE;

            end case;

        end if;
    end process;

    ----------------------------------------------------------------
    -- Output Logic
    ----------------------------------------------------------------

    unlock_led <= '1' when state = UNLOCK else '0';

    alarm_led <= '1' when state = ALARM else '0';

    ----------------------------------------------------------------
    -- 7-Segment Display
    ----------------------------------------------------------------

    process(state)
    begin

        case state is

            when IDLE =>
                seg_display <= "1111110"; -- 0

            when UNLOCK =>
                seg_display <= "0111110"; -- U

            when ALARM =>
                seg_display <= "1110111"; -- A

            when others =>
                seg_display <= "1001111"; -- E

        end case;

    end process;

end Behavioral;
