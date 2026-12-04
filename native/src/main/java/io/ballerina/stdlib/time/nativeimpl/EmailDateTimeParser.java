/*
 * Copyright (c) 2026, WSO2 LLC. (http://www.wso2.com).
 *
 * WSO2 LLC. licenses this file to you under the Apache License,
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

import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeFormatterBuilder;
import java.time.format.DateTimeParseException;
import java.time.format.ResolverStyle;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Parses RFC 5322 date-times, including the obsolete forms of RFC 5322 section 4.3.
 *
 * <p>The input is tokenised and rewritten into the canonical form
 * {@code [EEE, ]d MMM uuuu HH:mm[:ss] +HHMM[ (zone)]} before it is parsed, so a parse error quotes the canonical
 * text. Dates are resolved strictly, so an invalid date such as 30 Feb is rejected rather than adjusted. Comments
 * may appear between tokens, but may not contain nested parentheses or quoted pairs.
 *
 * @since 2.8.5
 */
final class EmailDateTimeParser {

    private static final DateTimeFormatter CANONICAL_FORMATTER = new DateTimeFormatterBuilder()
            .parseCaseInsensitive()
            .optionalStart().appendPattern("EEE, ").optionalEnd()
            .appendPattern("d MMM uuuu HH:mm")
            .optionalStart().appendPattern(":ss").optionalEnd()
            .appendPattern(" Z[ ][(z)]")
            .toFormatter(Locale.ENGLISH)
            .withResolverStyle(ResolverStyle.STRICT);
    // CFWS: folding whitespace or a comment, allowed between tokens by RFC 5322 section 4.3.
    private static final String CFWS = "(?:\\s|\\([^()]*+\\))";
    // Possessive quantifiers keep matching linear in the input length.
    private static final Pattern DATE_TIME = Pattern.compile(
            CFWS + "*+(?:([A-Za-z]{3})" + CFWS + "*+," + CFWS + "*+)?(\\d{1,2})" + CFWS + "++([A-Za-z]{3})" + CFWS +
                    "++(\\d{2,4})" + CFWS + "++(\\d{2})" + CFWS + "*+:" + CFWS + "*+(\\d{2})(?:" + CFWS + "*+:" + CFWS +
                    "*+(\\d{2}))?" + CFWS + "++([+-]\\d{4}|[A-Za-z]{1,3})(?:\\s*+\\(([^()]*+)\\))?\\s*+");
    // Military zones other than Z are also read as -0000, as RFC 5322 section 4.3 recommends.
    private static final Pattern MILITARY_ZONE = Pattern.compile("[A-IK-Z]");
    private static final Map<String, String> OBSOLETE_ZONE_OFFSETS = Map.of(
            "UT", "+0000", "GMT", "+0000", "EST", "-0500", "EDT", "-0400", "CST", "-0600", "CDT", "-0500",
            "MST", "-0700", "MDT", "-0600", "PST", "-0800", "PDT", "-0700");

    private EmailDateTimeParser() {
    }

    static ZonedDateTime parse(String text) {

        Matcher matcher = DATE_TIME.matcher(text);
        if (!matcher.matches()) {
            return ZonedDateTime.parse(text, CANONICAL_FORMATTER);
        }
        try {
            return ZonedDateTime.parse(toCanonical(matcher, true), CANONICAL_FORMATTER);
        } catch (DateTimeParseException e) {
            if (matcher.group(9) == null) {
                throw e;
            }
        }
        // A comment that is not a zone name is free text, which RFC 5322 allows.
        return ZonedDateTime.parse(toCanonical(matcher, false), CANONICAL_FORMATTER);
    }

    private static String toCanonical(Matcher matcher, boolean includeComment) {

        StringBuilder canonical = new StringBuilder();
        if (matcher.group(1) != null) {
            canonical.append(matcher.group(1)).append(", ");
        }
        canonical.append(matcher.group(2)).append(' ').append(matcher.group(3)).append(' ')
                .append(expandYear(matcher.group(4))).append(' ').append(matcher.group(5)).append(':')
                .append(matcher.group(6));
        if (matcher.group(7) != null) {
            canonical.append(':').append(matcher.group(7));
        }
        canonical.append(' ').append(toOffset(matcher.group(8)));
        if (includeComment && matcher.group(9) != null) {
            canonical.append(" (").append(matcher.group(9).strip()).append(')');
        }
        return canonical.toString();
    }

    // RFC 5322 section 4.3: a two-digit year below 50 is in the 2000s; other short years are offset from 1900.
    private static String expandYear(String year) {

        if (year.length() == 4) {
            return year;
        }
        int value = Integer.parseInt(year);
        return String.valueOf(year.length() == 2 && value < 50 ? 2000 + value : 1900 + value);
    }

    private static String toOffset(String zone) {

        if (zone.charAt(0) == '+' || zone.charAt(0) == '-') {
            return zone;
        }
        String upperCaseZone = zone.toUpperCase(Locale.ROOT);
        String offset = OBSOLETE_ZONE_OFFSETS.get(upperCaseZone);
        if (offset != null) {
            return offset;
        }
        return MILITARY_ZONE.matcher(upperCaseZone).matches() ? "+0000" : zone;
    }
}
