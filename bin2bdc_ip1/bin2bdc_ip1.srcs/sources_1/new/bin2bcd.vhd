library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Double-dabble tuan tu: moi chu ky xu ly 1 bit, xong sau 32 chu ky
entity bin2bcd is
    Port (
        clk    : in  STD_LOGIC;
        rst_n  : in  STD_LOGIC;                        -- reset muc thap
        start  : in  STD_LOGIC;                        -- xung 1 chu ky
        binary : in  STD_LOGIC_VECTOR(31 downto 0);
        done   : out STD_LOGIC;
        bcd    : out STD_LOGIC_VECTOR(39 downto 0)
    );
end bin2bcd;

architecture Behavioral of bin2bcd is
    signal sh    : unsigned(31 downto 0) := (others => '0');
    signal acc   : unsigned(39 downto 0) := (others => '0');
    signal count : integer range 0 to 32 := 0;
    signal ready : STD_LOGIC := '0';
begin
    process(clk)
        variable temp : unsigned(39 downto 0);
    begin
        if rising_edge(clk) then
            if rst_n = '0' then
                sh <= (others => '0'); acc <= (others => '0');
                count <= 0; ready <= '0';
            elsif start = '1' then
                sh <= unsigned(binary); acc <= (others => '0');
                count <= 32; ready <= '0';
            elsif count > 0 then
                temp := acc;
                -- Hieu chinh cac chu so BCD
                for j in 0 to 9 loop
                    if temp(j*4+3 downto j*4) >= 5 then
                        temp(j*4+3 downto j*4) := temp(j*4+3 downto j*4) + 3;
                    end if;
                end loop;
                -- Dich trai va dua bit nhi phan vao
                acc   <= temp(38 downto 0) & sh(31);
                sh    <= sh(30 downto 0) & '0';
                count <= count - 1;
                if count = 1 then
                    ready <= '1';
                end if;
            end if;
        end if;
    end process;

    done <= ready;
    bcd  <= std_logic_vector(acc);
end Behavioral;
