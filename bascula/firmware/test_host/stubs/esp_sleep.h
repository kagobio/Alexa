#pragma once
typedef int gpio_num_t;
extern int g_sleeps, g_wakePin, g_wakeLevel;
inline int esp_sleep_enable_ext0_wakeup(gpio_num_t p, int l) { g_wakePin = p; g_wakeLevel = l; return 0; }
inline void esp_deep_sleep_start() { g_sleeps++; }
