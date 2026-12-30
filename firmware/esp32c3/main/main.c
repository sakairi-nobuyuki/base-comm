#include <stdio.h>
#include <string.h>
#include "driver/spi_slave.h"
#include "esp_check.h"
#include "esp_log.h"
#include "freertos/FreeRTOS.h"

#define PIN_MOSI 7
#define PIN_MISO 3
#define PIN_SCLK 6
#define PIN_CS   10
#define PACKET_LEN 8

static const char *TAG = "rover_spi";

void app_main(void)
{
    const spi_bus_config_t buscfg = {
        .mosi_io_num = PIN_MOSI,
        .miso_io_num = PIN_MISO,
        .sclk_io_num = PIN_SCLK,
        .quadwp_io_num = -1,
        .quadhd_io_num = -1,
    };
    const spi_slave_interface_config_t slvcfg = {
        .spics_io_num = PIN_CS,
        .queue_size = 1,
        .mode = 0,
    };
    ESP_ERROR_CHECK(spi_slave_initialize(SPI2_HOST, &buscfg, &slvcfg, SPI_DMA_DISABLED));

    // SPI is full duplex. This response is preloaded BEFORE master clocks data.
    const uint8_t tx[PACKET_LEN] = { 'R', 'E', 'A', 'D', 'Y', 0, 0, 0 };
    uint8_t rx[PACKET_LEN];
    ESP_LOGI(TAG, "SPI slave initialized: MOSI=%d MISO=%d SCLK=%d CS=%d", PIN_MOSI, PIN_MISO, PIN_SCLK, PIN_CS);
    for (;;) {
        memset(rx, 0, sizeof(rx));
        spi_slave_transaction_t t = {
            .length = PACKET_LEN * 8,
            .tx_buffer = tx,
            .rx_buffer = rx,
        };
        ESP_LOGI(TAG, "Waiting for SPI transaction...");
        ESP_ERROR_CHECK(spi_slave_transmit(SPI2_HOST, &t, portMAX_DELAY));
        ESP_LOGI(TAG, "Received %u bytes: %.*s", (unsigned)(t.trans_len / 8), (int)(t.trans_len / 8), (const char *)rx);
    }
}
