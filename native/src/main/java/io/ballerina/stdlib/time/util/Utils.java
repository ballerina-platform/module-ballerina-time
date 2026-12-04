/*
 * Copyright (c) 2021, WSO2 Inc. (http://www.wso2.org) All Rights Reserved.
 *
 * WSO2 Inc. licenses this file to you under the Apache License,
 * Version 2.0 (the "License"); you may not use this file except
 * in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing,
 * software distributed under the License is distributed on an
 * "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
 * KIND, either express or implied. See the License for the
 * specific language governing permissions and limitations
 * under the License.
 */
package io.ballerina.stdlib.time.util;

import io.ballerina.runtime.api.creators.ErrorCreator;
import io.ballerina.runtime.api.creators.ValueCreator;
import io.ballerina.runtime.api.utils.StringUtils;
import io.ballerina.runtime.api.values.BDecimal;
import io.ballerina.runtime.api.values.BError;
import io.ballerina.runtime.api.values.BMap;
import io.ballerina.runtime.api.values.BString;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DateTimeException;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.time.ZonedDateTime;
import java.time.temporal.ChronoField;
import java.util.HashMap;
import java.util.Map;

/**
 * Contains the generic utility APIs for the time package.
 *
 * @since 2.0.2
 */
public class Utils {

    private Utils() {

    }

    public static Map<String, Integer> zoneOffsetMapFromString(String dateTime) {

        Map<String, Integer> zone = new HashMap<>();
        if (dateTime.strip().startsWith("+")) {
            dateTime = dateTime.replaceFirst("\\+", "");
            String[] zoneInfo = dateTime.split(":");
            if (zoneInfo.length > 0 && zoneInfo[0] != null) {
                zone.put(Constants.ZONE_OFFSET_RECORD_HOUR, Integer.parseInt(zoneInfo[0]));
            }
            if (zoneInfo.length > 1 && zoneInfo[1] != null) {
                zone.put(Constants.ZONE_OFFSET_RECORD_MINUTE, Integer.parseInt(zoneInfo[1]));
            }
            if (zoneInfo.length > 2 && zoneInfo[2] != null) {
                zone.put(Constants.ZONE_OFFSET_RECORD_SECOND, Integer.parseInt(zoneInfo[2]));
            }
        } else if (dateTime.strip().startsWith("-")) {
            dateTime = dateTime.replaceFirst("\\-", "");
            String[] zoneInfo = dateTime.split(":");
            if (zoneInfo.length > 0 && zoneInfo[0] != null) {
                zone.put(Constants.ZONE_OFFSET_RECORD_HOUR, Integer.parseInt(zoneInfo[0]) * -1);
            }
            if (zoneInfo.length > 1 && zoneInfo[1] != null) {
                zone.put(Constants.ZONE_OFFSET_RECORD_MINUTE, Integer.parseInt(zoneInfo[1]) * -1);
            }
            if (zoneInfo.length > 2 && zoneInfo[2] != null) {
                zone.put(Constants.ZONE_OFFSET_RECORD_SECOND, Integer.parseInt(zoneInfo[2]) * -1);
            }
        }
        return zone;
    }

    public static BMap<BString, Object> createZoneOffsetFromZoneInfoMap(Map<String, Integer> zoneInfo) {

        BMap<BString, Object> zoneOffsetMap = ValueCreator.createRecordValue(ModuleUtils.getModule(),
                Constants.READABLE_ZONE_OFFSET_RECORD);
        if (zoneInfo.get(Constants.ZONE_OFFSET_RECORD_HOUR) != null) {
            zoneOffsetMap.put(Constants.ZONE_OFFSET_RECORD_HOUR_BSTRING,
                    zoneInfo.get(Constants.ZONE_OFFSET_RECORD_HOUR).longValue());
        } else {
            zoneOffsetMap.put(Constants.ZONE_OFFSET_RECORD_HOUR_BSTRING, 0);
        }

        if (zoneInfo.get(Constants.ZONE_OFFSET_RECORD_MINUTE) != null) {
            zoneOffsetMap.put(Constants.ZONE_OFFSET_RECORD_MINUTE_BSTRING,
                    zoneInfo.get(Constants.ZONE_OFFSET_RECORD_MINUTE).longValue());
        } else {
            zoneOffsetMap.put(Constants.ZONE_OFFSET_RECORD_MINUTE_BSTRING, 0);
        }

        if (zoneInfo.get(Constants.ZONE_OFFSET_RECORD_SECOND) != null) {
            zoneOffsetMap.put(Constants.ZONE_OFFSET_RECORD_SECOND_BSTRING,
                    zoneInfo.get(Constants.ZONE_OFFSET_RECORD_SECOND).longValue());
        }
        zoneOffsetMap.freezeDirect();
        return zoneOffsetMap;
    }

    public static ZonedDateTime createZoneDateTimeFromCivilValues(long year, long month, long day, long hour,
                                                                  long minute, BDecimal second, long zoneHour,
                                                                  long zoneMinute, BDecimal zoneSecond,
                                                                  BString zoneAbbr, String zoneHandling) {

        return createZoneDateTimeFromCivilValues(year, month, day, hour, minute, second, zoneHour, zoneMinute,
                zoneSecond, zoneAbbr, zoneHandling, false, false);
    }

    public static ZonedDateTime createZoneDateTimeFromCivilValues(long year, long month, long day, long hour,
                                                                  long minute, BDecimal second, long zoneHour,
                                                                  long zoneMinute, BDecimal zoneSecond,
                                                                  BString zoneAbbr, String zoneHandling,
                                                                  boolean hasZoneOffset,
                                                                  boolean laterOffsetAtOverlap) {

        ZoneId zoneId;
        if (Constants.HeaderZoneHandling.PREFER_ZONE_OFFSET.toString().equals(zoneHandling)) {
            zoneId = ZoneId.of(createZoneOffset(zoneHour, zoneMinute, zoneSecond).toString());
        } else {
            zoneId = ZoneId.of(zoneAbbr.getValue());
        }
        ZonedDateTime zonedDateTime = ZonedDateTime.of(
                createLocalDateTimeFromCivilValues(year, month, day, hour, minute, second), zoneId);
        if (hasZoneOffset) {
            // When a region zone has two valid offsets, an explicit matching offset picks the occurrence.
            ZoneOffset zoneOffset = toZoneOffsetOrNull(zoneHour, zoneMinute, zoneSecond);
            ZonedDateTime withZoneOffset = ZonedDateTime.ofLocal(zonedDateTime.toLocalDateTime(), zoneId, zoneOffset);
            if (withZoneOffset.getOffset().equals(zoneOffset)) {
                return withZoneOffset;
            }
        }
        return laterOffsetAtOverlap ? zonedDateTime.withLaterOffsetAtOverlap() : zonedDateTime;
    }

    // An offset that is not a valid ZoneOffset cannot match, so the abbreviation-based resolution applies.
    private static ZoneOffset toZoneOffsetOrNull(long zoneHour, long zoneMinute, BDecimal zoneSecond) {
        try {
            return createZoneOffset(zoneHour, zoneMinute, zoneSecond);
        } catch (DateTimeException e) {
            return null;
        }
    }

    public static LocalDateTime createLocalDateTimeFromCivilValues(long year, long month, long day, long hour,
                                                                   long minute, BDecimal second) {

        BigDecimal roundedSecond = second.decimalValue().setScale(9, RoundingMode.HALF_UP);
        BigDecimal wholeSecond = roundedSecond.setScale(0, RoundingMode.FLOOR);
        int nanoSecond = roundedSecond.subtract(wholeSecond).multiply(Constants.ANALOG_GIGA).intValueExact();
        return LocalDateTime.of(ChronoField.YEAR.checkValidIntValue(year),
                ChronoField.MONTH_OF_YEAR.checkValidIntValue(month), ChronoField.DAY_OF_MONTH.checkValidIntValue(day),
                ChronoField.HOUR_OF_DAY.checkValidIntValue(hour), ChronoField.MINUTE_OF_HOUR.checkValidIntValue(minute),
                toCivilField(ChronoField.SECOND_OF_MINUTE, wholeSecond), nanoSecond);
    }

    public static ZoneOffset createZoneOffset(long hours, long minutes, BDecimal seconds) {

        return ZoneOffset.ofHoursMinutesSeconds(toZoneOffsetField(hours, "hours"),
                toZoneOffsetField(minutes, "minutes"),
                toZoneOffsetField(seconds.decimalValue().setScale(0, RoundingMode.HALF_UP), "seconds"));
    }

    private static int toCivilField(ChronoField field, BigDecimal value) {
        try {
            return field.checkValidIntValue(value.longValueExact());
        } catch (ArithmeticException e) {
            throw new DateTimeException("Invalid value for " + field + ": " + value.toPlainString(), e);
        }
    }

    private static int toZoneOffsetField(long value, String field) {
        if (value < Integer.MIN_VALUE || value > Integer.MAX_VALUE) {
            throw new DateTimeException("Zone offset " + field + " not in valid range: value " + value);
        }
        return (int) value;
    }

    private static int toZoneOffsetField(BigDecimal value, String field) {
        try {
            return toZoneOffsetField(value.longValueExact(), field);
        } catch (ArithmeticException e) {
            throw new DateTimeException("Zone offset " + field + " not in valid range: value " +
                    value.toPlainString(), e);
        }
    }

    public static BError createError(Errors errorType, String errorMsg) {

        return ErrorCreator.createError(ModuleUtils.getModule(), errorType.name(),
                StringUtils.fromString(errorMsg), null, null);
    }

    public static Duration createTimeDuration(int hours, int minutes, int seconds, int nanoSeconds) {
        return Duration.ofHours(hours).plusMinutes(minutes).plusSeconds(seconds).plusNanos(nanoSeconds);
    }

}
