#include "xparameters.h"
#include "xil_io.h"
#include "xil_printf.h"

/* Kiem tra lai ten macro trong xparameters.h neu bao loi "undeclared" */
#define BCD_BASE    XPAR_BIN2BCD_IP1_0_S00_AXI_BASEADDR
#define REG_BIN     0x00
#define REG_STATUS  0x04
#define REG_BCD_LO  0x08
#define REG_BCD_HI  0x0C

/* Ghi so vao IP, cho DONE, doc 10 chu so vao chuoi s (11 byte) */
static int bin2bcd(u32 x, char *s)
{
    u32 lo, hi, timeout = 100000;
    int i;

    Xil_Out32(BCD_BASE + REG_BIN, x);
    while (!(Xil_In32(BCD_BASE + REG_STATUS) & 0x1))
        if (--timeout == 0) return -1;

    lo = Xil_In32(BCD_BASE + REG_BCD_LO);
    hi = Xil_In32(BCD_BASE + REG_BCD_HI);

    for (i = 0; i < 8; i++)
        s[9 - i] = '0' + ((lo >> (4 * i)) & 0xF);
    s[1] = '0' + (hi & 0xF);
    s[0] = '0' + ((hi >> 4) & 0xF);
    s[10] = '\0';
    return 0;
}

/* Tinh bang phan mem de doi chieu */
static void sw_bcd(u32 x, char *s)
{
    int i;
    for (i = 9; i >= 0; i--) {
        s[i] = '0' + (x % 10);
        x /= 10;
    }
    s[10] = '\0';
}

static void run(u32 x)
{
    char hw[11], sw[11];
    int i, ok = 1;

    if (bin2bcd(x, hw) != 0) {
        xil_printf("Loi: IP khong bao DONE\r\n");
        return;
    }
    sw_bcd(x, sw);
    for (i = 0; i < 10; i++)
        if (hw[i] != sw[i]) ok = 0;

    xil_printf("BIN = 0x%08x -> BCD = %s  [%s]\r\n", x, hw, ok ? "DUNG" : "SAI");
}

/* Nhap so thap phan tu terminal, ket thuc bang Enter */
static u32 read_number(void)
{
    u32 v = 0;
    int n = 0;
    char c;

    while (1) {
        c = inbyte();
        if ((c == '\r' || c == '\n') && n > 0) break;
        if (c < '0' || c > '9') continue;
        if (v > 429496729u || (v == 429496729u && c > '5')) continue; /* tran 32 bit */
        v = v * 10 + (c - '0');
        n++;
        outbyte(c);
    }
    xil_printf("\r\n");
    return v;
}

int main(void)
{
    static const u32 test[] = {0u, 9u, 10u, 255u, 65535u, 1234567890u, 4294967295u};
    unsigned i;

    xil_printf("\r\n=== bin2bcd_ip - Phan Tien Dat - DT070207 - L02 ===\r\n");
    for (i = 0; i < sizeof(test) / sizeof(test[0]); i++)
        run(test[i]);

    while (1) {
        xil_printf("Nhap so (0..4294967295) roi nhan Enter: ");
        run(read_number());
    }
}
