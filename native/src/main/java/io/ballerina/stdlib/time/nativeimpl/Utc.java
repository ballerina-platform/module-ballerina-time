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

import io.ballerina.runtime.api.creators.TypeCreator;
import io.ballerina.runtime.api.creators.ValueCreator;
import io.ballerina.runtime.api.types.PredefinedTypes;
import io.ballerina.runtime.api.types.TupleType;
import io.ballerina.runtime.api.values.BArray;
import io.ballerina.runtime.api.values.BError;
import io.ballerina.stdlib.time.util.Constants;
import io.ballerina.stdlib.time.util.Errors;
import io.ballerina.stdlib.time.util.Utils;

import java.math.BigDecimal;
import java.math.BigInteger;
import java.math.MathContext;
import java.math.RoundingMode;
import java.time.DateTimeException;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.util.Arrays;
import java.util.Date;

import static io.ballerina.stdlib.time.util.Constants.ANALOG_GIGA;

/**
 * Contains the APIs related to Ballerina Utc type generation.
 *
 * @since 2.0.2
 */
public class Utc {

    public static final String INSTANT_YEARS = "from year -1000000000 to year 1000000000";
    public static final String DATE_TIME_YEARS = "from year -999999999 to year 999999999";
    public static final String EMAIL_YEARS = "from year 0 to year 9999";

    private static final BigInteger BIG_INTEGER_GIGA = ANALOG_GIGA.toBigInteger();

    // TODO: remove this workaround once ballerina-lang#44895 is fixed. The runtime interns this type and lazily
    //  resolves its flags and immutable type without safe publication, so resolve both here, under the class
    //  initialization lock.
    private static final TupleType UTC_TUPLE_TYPE = TypeCreator.createTupleType(
            Arrays.asList(PredefinedTypes.TYPE_INT, PredefinedTypes.TYPE_DECIMAL));

    static {
        UTC_TUPLE_TYPE.isAnydata();
        ValueCreator.createTupleValue(UTC_TUPLE_TYPE).freezeDirect();
    }

    private long secondsFromEpoc = 0;
    private BigDecimal lastSecondFraction = new BigDecimal(0);

    public Utc(Instant instant) {

        secondsFromEpoc = instant.getEpochSecond();
        lastSecondFraction = new BigDecimal(instant.getNano()).divide(ANALOG_GIGA, MathContext.DECIMAL128);
    }

    public Utc(Instant instant, int precision) {

        secondsFromEpoc = instant.getEpochSecond();
        lastSecondFraction = new BigDecimal(instant.getNano()).divide(ANALOG_GIGA, MathContext.DECIMAL128)
                .setScale(precision, RoundingMode.HALF_UP);
    }

    public Utc (BArray utc) {
        if (utc.getLength() == 2) {
            // Same normalisation as Instant.ofEpochSecond(seconds, nanos), but without int overflow of the nanos.
            BigInteger[] carryAndNanos = new BigDecimal(utc.getValues()[1].toString()).multiply(ANALOG_GIGA)
                    .toBigInteger().divideAndRemainder(BIG_INTEGER_GIGA);
            if (carryAndNanos[1].signum() < 0) {
                carryAndNanos[0] = carryAndNanos[0].subtract(BigInteger.ONE);
                carryAndNanos[1] = carryAndNanos[1].add(BIG_INTEGER_GIGA);
            }
            try {
                secondsFromEpoc = Math.addExact(utc.getInt(0), carryAndNanos[0].longValueExact());
            } catch (ArithmeticException e) {
                throw new DateTimeException("Instant exceeds minimum or maximum instant", e);
            }
            lastSecondFraction = new BigDecimal(carryAndNanos[1]);
        } else if (utc.getLength() == 1) {
            secondsFromEpoc = utc.getInt(0);
        }
    }

    public Utc (Date date) {
        // seconds = milliSeconds/1000;
        secondsFromEpoc = date.getTime() / 1000;
        // nanoSecondsAsFraction = (milliSeconds%1000)*(10^6)/(10^9);
        lastSecondFraction = new BigDecimal(date.getTime() % 1000)
                .divide(new BigDecimal(1000), MathContext.DECIMAL128)
                .setScale(Constants.UTC_MAX_PRECISION, RoundingMode.HALF_UP);
    }

    public Utc (long millis) {
        // seconds = milliSeconds/1000;
        secondsFromEpoc = millis / 1000;
        // nanoSecondsAsFraction = (milliSeconds%1000)*(10^6)/(10^9);
        lastSecondFraction = new BigDecimal(millis % 1000)
                .divide(new BigDecimal(1000), MathContext.DECIMAL128)
                .setScale(Constants.UTC_MAX_PRECISION, RoundingMode.HALF_UP);
    }

    public BArray build() {
        BArray utcTuple = ValueCreator.createTupleValue(UTC_TUPLE_TYPE);
        utcTuple.add(0, secondsFromEpoc);
        utcTuple.add(1, ValueCreator.createDecimalValue(lastSecondFraction));
        utcTuple.freezeDirect();
        return utcTuple;
    }

    /**
     * Returns {@code utc1 - utc2} in seconds for two Ballerina {@code time:Utc} values. It works on epoch
     * nanoseconds as a BigInteger, so it supports the full {@code int} range of seconds and any fraction, and it
     * truncates sub-nanosecond digits as {@code Instant}-based conversions do.
     */
    public static BigDecimal secondsBetween(BArray utc1, BArray utc2) {
        return new BigDecimal(epochNanos(utc1).subtract(epochNanos(utc2))).divide(ANALOG_GIGA);
    }

    private static BigInteger epochNanos(BArray utc) {
        BigInteger nanos = new BigDecimal(utc.getValues()[1].toString()).multiply(ANALOG_GIGA).toBigInteger();
        return BigInteger.valueOf(utc.getInt(0)).multiply(BIG_INTEGER_GIGA).add(nanos);
    }

    public Instant generateInstant() {
        return Instant.ofEpochSecond(secondsFromEpoc, lastSecondFraction.intValue());
    }

    public ZonedDateTime generateZonedDateAtZ() {
        return Instant.ofEpochSecond(secondsFromEpoc, lastSecondFraction.intValue()).atZone(ZoneId.of("Z"));
    }

    /**
     * Converts a Ballerina {@code time:Utc} to an Instant, panicking with a {@code time:Error} that states
     * {@code supportedYears} when the value cannot be represented.
     */
    public static Instant toInstant(BArray utc, String supportedYears) {
        try {
            return new Utc(utc).generateInstant();
        } catch (DateTimeException e) {
            throw createUtcOutOfRangeError(utc, supportedYears);
        }
    }

    public static ZonedDateTime toZonedDateTime(BArray utc, ZoneId zoneId, String supportedYears) {
        Instant instant = toInstant(utc, supportedYears);
        try {
            return instant.atZone(zoneId);
        } catch (DateTimeException e) {
            throw createUtcOutOfRangeError(utc, supportedYears);
        }
    }

    public static BError createUtcOutOfRangeError(BArray utc, String supportedYears) {
        return Utils.createError(Errors.FormatError, "UTC value [" + utc.getInt(0) + ", " + utc.getValues()[1] +
                "] is outside the supported range, " + supportedYears);
    }
}
