library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_bin2bcd is
end tb_bin2bcd;

architecture Behavioral of tb_bin2bcd is
    signal clk    : STD_LOGIC := '0';
    signal rst_n  : STD_LOGIC := '0';
    signal start  : STD_LOGIC := '0';
    signal binary : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal done   : STD_LOGIC;
    signal bcd    : STD_LOGIC_VECTOR(39 downto 0);
    signal stop   : boolean := false;
begin
    clk <= not clk after 5 ns when not stop;

    uut: entity work.bin2bcd
        port map (clk => clk, rst_n => rst_n, start => start,
                  binary => binary, done => done, bcd => bcd);

    process
        procedure test(v : std_logic_vector(31 downto 0);
                       expect : std_logic_vector(39 downto 0)) is
        begin
            wait until falling_edge(clk);
            binary <= v; start <= '1';
            wait until falling_edge(clk);
            start <= '0';
            wait until done = '1';
            wait until falling_edge(clk);
            assert bcd = expect report "SAI ket qua" severity error;
            wait for 40 ns;
        end procedure;
    begin
        wait for 30 ns;
        rst_n <= '1';
        test(std_logic_vector(to_unsigned(123, 32)),       x"0000000123");
        test(std_logic_vector(to_unsigned(456, 32)),       x"0000000456");
        test(std_logic_vector(to_unsigned(12345, 32)),     x"0000012345");
        test(std_logic_vector(to_unsigned(999999999, 32)), x"0999999999");
        test(x"FFFFFFFF",                                  x"4294967295");
        report "Ket thuc mo phong";
        stop <= true;
        wait;
    end process;
end Behavioral;
