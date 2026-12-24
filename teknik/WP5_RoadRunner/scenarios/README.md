# Senaryolar

RoadRunner proje bütünlüğü için asıl dosyalar [WP5/Scenarios](../scenes/WP5/Scenarios/) altında durur.

| Dosya | Süre | Araçlar |
|---|---:|---|
| S2_ACC_1.rrscenario | 1 s test | Vehicle_0 |
| S2_ACC_2.rrscenario | 1 s test | Vehicle_0 ve Vehicle_1 |
| S2_ACC.rrscenario | 40 s | Vehicle_0–3 |
| S2_CACC.rrscenario | 40 s | Vehicle_0–3 |
| S4_ACC.rrscenario | 70 s | Vehicle_0–3 |
| S4_CACC.rrscenario | 70 s | Vehicle_0–3 |

Süreyi MATLAB başlatıcısı MaxSimulationTime ile belirler. Tek ve iki araçlı bağlantı denemeleri tam koşunun ilk saniyesini kullanır. Simulink davranışlarının yolu taşınan projede run_WP5 ile yeniden bağlanır. Sahnede yalnızca Highway.rrscene kullanılır.
