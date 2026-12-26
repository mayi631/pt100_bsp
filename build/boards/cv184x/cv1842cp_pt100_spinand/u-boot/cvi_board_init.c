int cvi_board_init(void)
{
#if 0 /* pinmux set in alios */
        PINMUX_CONFIG(IIC0_SCL, CV_SCL0__CR_4WTDI);
        PINMUX_CONFIG(IIC0_SDA, CV_SDA0__CR_4WTDO);

        PINMUX_CONFIG(PAD_MIPI_TXP1, IIC2_SCL);
        PINMUX_CONFIG(PAD_MIPI_TXM1, IIC2_SDA);
        PINMUX_CONFIG(PAD_MIPI_TXP0, XGPIOC_13);
        PINMUX_CONFIG(PAD_MIPI_TXM0, CAM_MCLK1);

#endif
        /* AI_LED & sensor */
        /* eth to gpio */
        mmio_write_32(0x03009804, (mmio_read_32(0x03009804)) | 0x1);
        mmio_write_32(0x03009808, (mmio_read_32(0x03009808) & (~0x1f)) | 0x1);
        mmio_write_32(0x03009800, 0x0905);
        mdelay(1);
        mmio_write_32(0x0300907c, (mmio_read_32(0x0300907c) & (~0x1f00)) | 0x500);
        mmio_write_32(0x03009050, 0x4000);
        mmio_write_32(0x03009078, 0x0f00);
        mmio_write_32(0x03009074, 0x606);
        mmio_write_32(0x03009070, 0x606);

        /* AI_LED default choice */
        PINMUX_CONFIG(PAD_ETH_RXP, XGPIOB_27);
        /* CAM_LED */
        PINMUX_CONFIG(PWR_GPIO0, PWR_GPIO_0);

        /* 4G */
        PINMUX_CONFIG(PWR_WAKEUP0, PWR_GPIO_6);         /* power source */

        /* tp */
        PINMUX_CONFIG(IIC0_SCL, CV_SCL0__CR_4WTDI);
        PINMUX_CONFIG(IIC0_SDA, CV_SDA0__CR_4WTDO);
        PINMUX_CONFIG(SD0_PWR_EN, XGPIOA_14);           /* INT */
        PINMUX_CONFIG(AUX0, XGPIOA_30);
        /* change debug i2c to i2c4, so can use i2c0 */
        mmio_write_32(0x030000b4, 0x84);

        /* sensor */
        PINMUX_CONFIG(PAD_ETH_TXP, IIC1_SCL);
        PINMUX_CONFIG(PAD_ETH_TXM, IIC1_SDA);
        PINMUX_CONFIG(GPIO_RTX, CAM_MCLK0);

        /* disable uart0 */
        // PINMUX_CONFIG(UART0_RX, XGPIOA_17);
        // PINMUX_CONFIG(UART0_TX, XGPIOA_16);

        PINMUX_CONFIG(SPK_EN, XGPIOA_15);
        PINMUX_CONFIG(SD1_D3, PWR_GPIO_18);
        PINMUX_CONFIG(SD1_D2, PWR_GPIO_19);
        PINMUX_CONFIG(SD1_D1, PWR_GPIO_20);
        PINMUX_CONFIG(SD1_D0, PWR_GPIO_21);
        mmio_write_32(0x03020004, mmio_read_32(0x03020004) & ~(1U << 15));
        mmio_write_32(0x05021004, mmio_read_32(0x05021004) & ~(0xfU << 18));
        mmio_write_32(0x03001908, (mmio_read_32(0x03001908) & ~0xcU) | 0x4U);
        mmio_write_32(0x05027058, (mmio_read_32(0x05027058) & ~0xcU) | 0x4U);
        mmio_write_32(0x0502705c, (mmio_read_32(0x0502705c) & ~0xcU) | 0x4U);
        mmio_write_32(0x05027060, (mmio_read_32(0x05027060) & ~0xcU) | 0x4U);
        mmio_write_32(0x05027064, (mmio_read_32(0x05027064) & ~0xcU) | 0x4U);

        mmio_write_32(0x03020000, mmio_read_32(0x03020000) & ~(1U << 30));
        mmio_write_32(0x03020004, mmio_read_32(0x03020004) | (1U << 30));
        mmio_write_32(0x03021000, mmio_read_32(0x03021000) & ~(1U << 27));
        mmio_write_32(0x03021004, mmio_read_32(0x03021004) | (1U << 27));
        mmio_write_32(0x05021000, mmio_read_32(0x05021000) & ~(1U << 8));
        mmio_write_32(0x05021004, mmio_read_32(0x05021004) | (1U << 8));
        PINMUX_CONFIG(PWR_BUTTON1, PWR_GPIO_8);
        PINMUX_CONFIG(SD1_CLK, SPI2_SCK);
        PINMUX_CONFIG(SD1_CMD, SPI2_SDO);

        return 0;
}
