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
package io.ballerina.stdlib.time.nativeimpl;

import io.ballerina.runtime.api.values.BArray;
import io.ballerina.runtime.api.values.BDecimal;
import io.ballerina.runtime.api.values.BMap;
import io.ballerina.runtime.api.values.BObject;
import io.ballerina.runtime.api.values.BString;
import io.ballerina.stdlib.time.util.Errors;
import io.ballerina.stdlib.time.util.Utils;

import java.time.DateTimeException;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.time.ZonedDateTime;
import java.time.zone.ZoneRulesException;

/**
 * Contains the extern APIs related to Ballerina TimeZone type generations and operations.
 *
 * @since 2.0.2
 */
public class TimeZoneExternUtils {

    private static final String ZONE_ID_ENTRY = "zoneId";

    private TimeZoneExternUtils() {

    }

    public static Object externTimeZoneInitWithSystemZone(BObject timeZoneObj) {

        try {
            Zone zone = new Zone();
            timeZoneObj.addNativeData(ZONE_ID_ENTRY, zone);
            return null;
        } catch (DateTimeException e) {
            return Utils.createError(Errors.FormatError, e.getMessage());
        }
    }

    public static Object externTimeZoneInitWithId(BObject timeZoneObj, BString zoneId) {

        try {
            Zone zone = new Zone(zoneId.getValue());
            timeZoneObj.addNativeData(ZONE_ID_ENTRY, zone);
            return null;
        } catch (ZoneRulesException e) {
            return Utils.createError(Errors.FormatError,
                    "Invalid zone ID '" + zoneId.getValue() + "': unknown time-zone region");
        } catch (DateTimeException e) {
            return Utils.createError(Errors.FormatError,
                    "Invalid zone ID '" + zoneId.getValue() + "': " + e.getMessage());
        }
    }

    public static Object externTimeZoneFixedOffset(BObject timeZoneObj) {

        Zone zone = (Zone) timeZoneObj.getNativeData(ZONE_ID_ENTRY);
        return zone.isFixedOffset();
    }

    public static Object externTimeZoneUtcFromCivil(BObject timeZoneObj, long year, long month, long day, long hour,
                                                    long minute, BDecimal second, long zoneHour, long zoneMinute,
                                                    BDecimal zoneSecond, BString zoneAbbr, BString zoneHandling,
                                                    boolean hasZoneOffset, boolean laterOffsetAtOverlap) {

        try {
            Zone zone = (Zone) timeZoneObj.getNativeData(ZONE_ID_ENTRY);
            ZonedDateTime zonedDateTime = Utils.createZoneDateTimeFromCivilValues(year, month, day, hour, minute,
                    second, zoneHour, zoneMinute, zoneSecond, zoneAbbr, zoneHandling.getValue(), hasZoneOffset,
                    laterOffsetAtOverlap);
            return zone.utcFromCivil(new Civil(zonedDateTime)).build();
        } catch (DateTimeException e) {
            return Utils.createError(Errors.FormatError, e.getMessage());
        }
    }

    public static Object externTimeZoneUtcFromLocalCivil(BObject timeZoneObj, long year, long month, long day,
                                                         long hour, long minute, BDecimal second, long zoneHour,
                                                         long zoneMinute, BDecimal zoneSecond,
                                                         boolean hasZoneOffset, boolean laterOffsetAtOverlap) {

        try {
            Zone zone = (Zone) timeZoneObj.getNativeData(ZONE_ID_ENTRY);
            LocalDateTime localDateTime = Utils.createLocalDateTimeFromCivilValues(year, month, day, hour, minute,
                    second);
            ZoneOffset utcOffset = hasZoneOffset ? Utils.createZoneOffset(zoneHour, zoneMinute, zoneSecond) : null;
            return zone.utcFromLocalDateTime(localDateTime, utcOffset, laterOffsetAtOverlap).build();
        } catch (DateTimeException e) {
            return Utils.createError(Errors.FormatError, e.getMessage());
        }
    }

    public static BMap externTimeZoneUtcToCivil(BObject timeZoneObj, BArray utc) {

        Zone zone = (Zone) timeZoneObj.getNativeData(ZONE_ID_ENTRY);
        try {
            return zone.utcToCivil(new Utc(utc)).build();
        } catch (DateTimeException e) {
            throw Utc.createUtcOutOfRangeError(utc, Utc.DATE_TIME_YEARS);
        }
    }

    public static Object externTimeZoneCivilAddDuration(BObject timeZoneObj, long year, long month,
                                                        long day, long hour, long minute, BDecimal second,
                                                        long zoneHour, long zoneMinute, BDecimal zoneSecond,
                                                        BString zoneAbbrev, BString zoneHandling, long duYears,
                                                        long duMonths, long duDays, long duHours, long duMinutes,
                                                        BDecimal duSeconds, boolean hasZoneOffset,
                                                        boolean laterOffsetAtOverlap) {
        try {
            Zone zone = (Zone) timeZoneObj.getNativeData(ZONE_ID_ENTRY);
            ZonedDateTime zonedDateTime = Utils.createZoneDateTimeFromCivilValues(year, month, day, hour, minute,
                    second, zoneHour, zoneMinute, zoneSecond, zoneAbbrev, zoneHandling.getValue(), hasZoneOffset,
                    laterOffsetAtOverlap);
            CustomDuration customDuration = new CustomDuration(duYears, duMonths, duDays, duHours, duMinutes,
                    duSeconds);
            return zone.civilAddDuration(new Civil(zonedDateTime), customDuration);
        } catch (DateTimeException e) {
            return Utils.createError(Errors.FormatError, e.getMessage());
        }
    }

}
