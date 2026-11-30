package pe.platter.dining.application;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import pe.platter.catalog.application.DishService;
import pe.platter.catalog.domain.Dish;
import pe.platter.dining.domain.InteractionEvent;
import pe.platter.dining.domain.InteractionType;
import pe.platter.dining.infrastructure.InteractionEventRepository;
import pe.platter.dining.infrastructure.InteractionEventRepository.TypeTotal;
import pe.platter.restaurants.application.TableService;
import pe.platter.restaurants.domain.DiningTable;

/** US19: platos más explorados en AR y mesas con mayor interacción. */
@Service
public class AnalyticsService {

    private final InteractionEventRepository events;
    private final DishService dishes;
    private final TableService tables;

    AnalyticsService(InteractionEventRepository events, DishService dishes, TableService tables) {
        this.events = events;
        this.dishes = dishes;
        this.tables = tables;
    }

    @Transactional(readOnly = true)
    public Summary summary(UUID restaurantId, int days) {
        Instant since = Instant.now().minus(Duration.ofDays(days));
        Map<InteractionType, TypeTotal> totals = events.totalsByType(restaurantId, since).stream()
                .collect(Collectors.toMap(TypeTotal::getType, Function.identity()));
        Map<UUID, String> dishNames = dishes.list(restaurantId).stream()
                .collect(Collectors.toMap(Dish::getId, Dish::getName));
        Map<UUID, String> tableLabels = tables.list(restaurantId).stream()
                .collect(Collectors.toMap(DiningTable::getId, DiningTable::getLabel));

        List<TopDish> topDishes = events.totalsByDish(restaurantId, since, InteractionType.DISH_VIEW,
                        InteractionType.AR_LAUNCH).stream()
                .filter(d -> dishNames.containsKey(d.getDishId()))
                .map(d -> new TopDish(d.getDishId(), dishNames.get(d.getDishId()), d.getViews(), d.getArLaunches()))
                .sorted(Comparator.comparingLong(TopDish::arLaunches).thenComparingLong(TopDish::views).reversed())
                .limit(10)
                .toList();
        List<TopTable> topTables = events.scansByTable(restaurantId, since, InteractionType.QR_SCAN).stream()
                .filter(t -> tableLabels.containsKey(t.getTableId()))
                .limit(10)
                .map(t -> new TopTable(tableLabels.get(t.getTableId()), t.getScans()))
                .toList();
        TypeTotal arEnd = totals.get(InteractionType.AR_SESSION_END);
        double avgAr = arEnd == null || arEnd.getAvgDuration() == null ? 0
                : Math.round(arEnd.getAvgDuration() * 10) / 10.0;
        return new Summary(days, count(totals, InteractionType.QR_SCAN), count(totals, InteractionType.DISH_VIEW),
                count(totals, InteractionType.AR_LAUNCH), avgAr, topDishes, topTables);
    }

    /** T19.3: Exporta resumen, métricas diarias y desglose por plato y mesa en formato CSV UTF-8. */
    @Transactional(readOnly = true)
    public String exportCsv(UUID restaurantId, int days) {
        Summary sum = summary(restaurantId, days);
        Instant since = Instant.now().minus(Duration.ofDays(days));
        List<InteractionEvent> rawEvents = events
                .findByRestaurantIdAndOccurredAtGreaterThanEqualOrderByOccurredAtAsc(restaurantId, since);

        Map<LocalDate, DailyBucket> byDay = new TreeMap<>();
        for (InteractionEvent event : rawEvents) {
            LocalDate day = event.getOccurredAt().atZone(ZoneOffset.UTC).toLocalDate();
            DailyBucket bucket = byDay.computeIfAbsent(day, d -> new DailyBucket());
            bucket.record(event);
        }

        StringBuilder csv = new StringBuilder(512);
        csv.append("section,date,name,qr_scans,dish_views,ar_launches,avg_ar_seconds\n");
        csv.append("SUMMARY,,")
                .append(csvEscape("Last " + sum.days() + " days")).append(',')
                .append(sum.qrScans()).append(',')
                .append(sum.dishViews()).append(',')
                .append(sum.arLaunches()).append(',')
                .append(formatDecimal(sum.avgArSeconds())).append('\n');

        for (Map.Entry<LocalDate, DailyBucket> entry : byDay.entrySet()) {
            DailyBucket b = entry.getValue();
            csv.append("DAILY,")
                    .append(entry.getKey()).append(",,")
                    .append(b.qrScans).append(',')
                    .append(b.dishViews).append(',')
                    .append(b.arLaunches).append(',')
                    .append(formatDecimal(b.avgArSeconds())).append('\n');
        }

        for (TopDish dish : sum.topDishes()) {
            csv.append("DISH,,")
                    .append(csvEscape(dish.name())).append(",0,")
                    .append(dish.views()).append(',')
                    .append(dish.arLaunches()).append(",0.0\n");
        }

        for (TopTable table : sum.topTables()) {
            csv.append("TABLE,,")
                    .append(csvEscape(table.label())).append(',')
                    .append(table.scans()).append(",0,0,0.0\n");
        }

        return csv.toString();
    }

    private static String csvEscape(String value) {
        if (value == null) {
            return "";
        }
        boolean needsQuotes = value.indexOf(',') >= 0 || value.indexOf('"') >= 0
                || value.indexOf('\n') >= 0 || value.indexOf('\r') >= 0;
        if (!needsQuotes) {
            return value;
        }
        return "\"" + value.replace("\"", "\"\"") + "\"";
    }

    private static String formatDecimal(double value) {
        return String.format(Locale.ROOT, "%.1f", value);
    }

    private static long count(Map<InteractionType, TypeTotal> totals, InteractionType type) {
        TypeTotal total = totals.get(type);
        return total == null ? 0 : total.getTotal();
    }

    private static final class DailyBucket {
        long qrScans;
        long dishViews;
        long arLaunches;
        long arDurationSum;
        long arDurationCount;

        void record(InteractionEvent event) {
            switch (event.getType()) {
                case QR_SCAN -> qrScans++;
                case DISH_VIEW -> dishViews++;
                case AR_LAUNCH -> arLaunches++;
                case AR_SESSION_END -> {
                    if (event.getDurationSeconds() != null) {
                        arDurationSum += event.getDurationSeconds();
                        arDurationCount++;
                    }
                }
            }
        }

        double avgArSeconds() {
            return arDurationCount == 0 ? 0.0 : Math.round((arDurationSum * 10.0) / arDurationCount) / 10.0;
        }
    }

    public record Summary(int days, long qrScans, long dishViews, long arLaunches, double avgArSeconds,
            List<TopDish> topDishes, List<TopTable> topTables) {
    }

    public record TopDish(UUID dishId, String name, long views, long arLaunches) {
    }

    public record TopTable(String label, long scans) {
    }
}
