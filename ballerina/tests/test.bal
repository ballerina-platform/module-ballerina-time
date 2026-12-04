// Copyright (c) 2020 WSO2 Inc. (http://www.wso2.org) All Rights Reserved.
//
// WSO2 Inc. licenses this file to you under the Apache License,
// Version 2.0 (the "License"); you may not use this file except
// in compliance with the License.
// You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.
import ballerina/test;

@test:Config {}
isolated function testUtcNow() returns Error? {
    Utc oldUtc = check utcFromString("2007-12-03T10:15:30.00Z");
    Utc currentUtc = utcNow();
    test:assertTrue(currentUtc[0] > oldUtc[0]);
}

@test:Config {}
isolated function testUtcNowWithPrecision() {
    Utc currentUtc1 = utcNow();
    // length(str(0.123456789)) => 11
    test:assertEquals(currentUtc1[1].toString().length(), 11);

    Utc currentUtc2 = utcNow(6);
    // length(str(0.123456)) => 8
    test:assertEquals(currentUtc2[1].toString().length(), 8);

    Utc currentUtc3 = utcNow(3);
    // length(str(0.123)) => 5
    test:assertEquals(currentUtc3[1].toString().length(), 5);
}

@test:Config {}
isolated function testMonotonicNow() {
    Seconds time1 = monotonicNow();
    Seconds time2 = monotonicNow();
    test:assertTrue(time2 >= time1);
}

@test:Config {}
isolated function testUtcFromString() returns Error? {
    Utc utc = check utcFromString("2007-12-03T10:15:30.00Z");
    test:assertEquals(utc[0], 1196676930);
    test:assertEquals(utc[1], <decimal>0.0);
}

@test:Config {}
isolated function testUtcFromStringWithInvalidFormat() {
    Utc|Error err = utcFromString("2007-12-0310:15:30.00Z");
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(),
            "The provided string '2007-12-0310:15:30.00Z' does not adhere to the expected RFC 3339 format 'YYYY-MM-DDTHH:MM:SS.SSZ'. ");
}

@test:Config {}
isolated function testUtcToString() returns Error? {
    Utc utc = check utcFromString("1985-04-12T23:20:50.520Z");
    int expectedSecondsFromEpoch = 482196050;
    decimal expectedSecondFraction = 0.52;
    test:assertEquals(utc[0], expectedSecondsFromEpoch);
    test:assertEquals(utc[1], expectedSecondFraction);
    string utcString = utcToString(utc);
    test:assertEquals(utcString, "1985-04-12T23:20:50.520Z");
}

@test:Config {}
isolated function testUtcToStringWithoutFraction() {
    string utcString = utcToString([482196050]);
    test:assertEquals(utcString, "1985-04-12T23:20:50Z");
}

@test:Config {}
isolated function testUtcAddSeconds() returns Error? {
    Utc utc1 = check utcFromString("2021-04-12T23:20:50.520Z");
    Utc utc2 = utcAddSeconds(utc1, 20.900);
    string utcString = utcToString(utc2);
    test:assertEquals(utcString, "2021-04-12T23:21:11.420Z");
}

@test:Config {}
isolated function testUtcDiffSeconds() returns Error? {
    Utc utc1 = check utcFromString("2021-04-12T23:20:50.520Z");
    Utc utc2 = check utcFromString("2021-04-11T23:20:50.520Z");
    decimal expectedSeconds1 = 86400;
    test:assertEquals(utcDiffSeconds(utc1, utc2), expectedSeconds1);

    Utc utc3 = check utcFromString("2021-04-12T23:20:50.520Z");
    Utc utc4 = check utcFromString("2021-04-11T23:20:55.640Z");
    decimal expectedSeconds2 = 86394.88;
    test:assertEquals(utcDiffSeconds(utc3, utc4), expectedSeconds2);

    Utc utc5 = check utcFromString("2021-04-12T23:20:50.520Z");
    Utc utc6 = check utcFromString("2021-04-11T23:20:55.640Z");
    decimal expectedSecond3 = -86394.88;
    test:assertEquals(utcDiffSeconds(utc6, utc5), expectedSecond3);
}

@test:Config {}
isolated function testDateValidateUsingValidDate() {
    Date date = {year: 1994, month: 11, day: 7};
    Error? err = dateValidate(date);
    test:assertFalse(err is Error);
}

@test:Config {}
isolated function testDateValidateUsingInvalidDate() {
    // Invalid number of days for a leap year
    Date date1 = {year: 1994, month: 2, day: 29};
    Error? err1 = dateValidate(date1);
    test:assertTrue(err1 is Error);
    test:assertEquals((<Error>err1).message(), "Invalid date 'February 29' as '1994' is not a leap year");

    // Out of range month
    Date date2 = {year: 1994, month: 50, day: 10};
    Error? err2 = dateValidate(date2);
    test:assertTrue(err2 is Error);
    test:assertEquals((<Error>err2).message(), "Invalid value for MonthOfYear (valid values 1 - 12): 50");

    // Out of range day
    Date date3 = {year: 1994, month: 4, day: 60};
    Error? err3 = dateValidate(date3);
    test:assertTrue(err3 is Error);
    test:assertEquals((<Error>err3).message(), "Invalid value for DayOfMonth (valid values 1 - 28/31): 60");
}

@test:Config {}
isolated function testDayOfWeekUsingValidDate() {
    Date date = {year: 1994, month: 11, day: 7};
    test:assertEquals(dayOfWeek(date), MONDAY);
}

@test:Config {}
isolated function testDayOfWeekUsingInvalidDate() {
    Date date = {year: 1994, month: 2, day: 29};
    DayOfWeek|error err = trap dayOfWeek(date);
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(), "Invalid date 'February 29' as '1994' is not a leap year");
}

@test:Config {}
isolated function testUtcToCivil() returns Error? {
    Utc utc = check utcFromString("2021-04-12T23:20:50.520Z");
    Civil civil = utcToCivil(utc);
    Civil expectedCivil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52,
        timeAbbrev: "Z",
        dayOfWeek: MONDAY
    };
    test:assertEquals(civil, expectedCivil);
}

// Indication that local time zones are formatted correctly
@test:Config {}
isolated function testUtcFromCivil() returns Error? {
    Utc expectedUtc = check utcFromString("2021-04-12T23:20:50.520Z");
    ZoneOffset zoneOffset = {
        hours: 5,
        minutes: 30,
        seconds: <decimal>0.0
    };
    Civil civil = {
        year: 2021,
        month: 4,
        day: 13,
        hour: 4,
        minute: 50,
        second: 50.52,
        timeAbbrev: "Asia/Colombo",
        utcOffset: zoneOffset
    };
    Utc utc = check utcFromCivil(civil);
    test:assertEquals(utc, expectedUtc);
}

@test:Config {}
isolated function testUtcFromCivilWithoutSecond() returns Error? {
    Utc expectedUtc = check utcFromString("2021-04-12T23:20:00Z");
    ZoneOffset zoneOffset = {hours: 5, minutes: 30};
    Civil civil = {
        year: 2021,
        month: 4,
        day: 13,
        hour: 4,
        minute: 50,
        timeAbbrev: "Asia/Colombo",
        utcOffset: zoneOffset
    };
    Utc utc = check utcFromCivil(civil);
    test:assertEquals(utc, expectedUtc);
}

@test:Config {}
isolated function testUtcFromCivilWithInvalidValue() {
    ZoneOffset zoneOffset = {hours: 5, minutes: 30};
    Civil civil = {
        year: 2021,
        month: 4,
        day: 13,
        hour: 4,
        minute: 70,
        timeAbbrev: "Asia/Colombo",
        utcOffset: zoneOffset
    };
    Utc|Error err = utcFromCivil(civil);
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(), "Invalid value for MinuteOfHour (valid values 0 - 59): 70");
}

@test:Config {}
isolated function testUtcFromCivilWithoutOffset() {
    Civil civil = {
        year: 2021,
        month: 4,
        day: 13,
        hour: 4,
        minute: 70,
        timeAbbrev: "Asia/Colombo"
    };
    Utc|Error err = utcFromCivil(civil);
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(), "civilTime.utcOffset must not be null");
}

@test:Config {}
isolated function testCivilFromString() returns Error? {
    string dateString = "2021-04-12T23:20:50.520Z";
    Civil civil = check civilFromString(dateString);
    Utc utc = check utcFromString(dateString);
    Civil expectedCivil = utcToCivil(utc);
    expectedCivil.utcOffset = {hours: 0, minutes: 0};
    test:assertEquals(civil, expectedCivil);
}

@test:Config {}
isolated function testCivilFromStringWithZone() returns Error? {
    string dateString = "2021-04-12T23:20:50.520+05:30[Asia/Colombo]";
    ZoneOffset zoneOffset = {hours: 5, minutes: 30};
    Civil expectedCivil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52,
        timeAbbrev: "Asia/Colombo",
        utcOffset: zoneOffset,
        dayOfWeek: MONDAY
    };
    Civil civil = check civilFromString(dateString);
    test:assertEquals(civil, expectedCivil);
}

@test:Config {}
isolated function testCivilFromStringWithoutZone() returns Error? {
    string dateString = "2021-04-12T23:20:50.520Z";
    Civil expectedCivil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52,
        timeAbbrev: "Z",
        utcOffset: {hours: 0, minutes: 0},
        dayOfWeek: MONDAY
    };
    Civil civil = check civilFromString(dateString);
    test:assertEquals(civil, expectedCivil);
}

@test:Config {}
isolated function testCivilFromStringWithoutSecond() returns Error? {
    string dateString = "2021-04-12T23:20+05:30[Asia/Colombo]";
    ZoneOffset zoneOffset = {hours: 5, minutes: 30};
    Civil expectedCivil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        timeAbbrev: "Asia/Colombo",
        utcOffset: zoneOffset,
        dayOfWeek: MONDAY
    };
    Civil civil = check civilFromString(dateString);
    test:assertEquals(civil, expectedCivil);
}

@test:Config {}
isolated function testCivilFromStringWithoutZoneMinutes() returns Error? {
    string dateString = "2021-04-12T23:20:50.520+05";
    ZoneOffset zoneOffset = {hours: 5, minutes: 0};
    Civil expectedCivil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52,
        timeAbbrev: "+05:00",
        utcOffset: zoneOffset,
        dayOfWeek: MONDAY
    };
    Civil civil = check civilFromString(dateString);
    test:assertEquals(civil, expectedCivil);
}

@test:Config {}
isolated function testCivilFromStringWithZoneSeconds() returns Error? {
    string dateString = "2021-04-12T23:20:50.520+05:30:45";
    ZoneOffset zoneOffset = {hours: 5, minutes: 30, seconds: 45d};
    Civil expectedCivil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52,
        timeAbbrev: "+05:30:45",
        utcOffset: zoneOffset,
        dayOfWeek: MONDAY
    };
    Civil civil = check civilFromString(dateString);
    test:assertEquals(civil, expectedCivil);
}

@test:Config {}
isolated function testCivilFromStringWithInvalidInput() {
    string dateString = "2021-04-12T23:20:50.520.05:30:45";
    Civil|Error err = civilFromString(dateString);
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(), "Text '2021-04-12T23:20:50.520.05:30:45' could not be parsed at index 23");
}

@test:Config {}
isolated function testCivilToString() returns Error? {
    ZoneOffset zoneOffset = {hours: 5, minutes: 30};
    Civil civil = {
        year: 2021,
        month: 3,
        day: 5,
        hour: 0,
        minute: 33,
        second: 28.839564,
        timeAbbrev: "Asia/Colombo",
        utcOffset: zoneOffset
    };
    string civilStr = check civilToString(civil);
    string expectedStr = "2021-03-05T00:33:28.839564+05:30";
    test:assertEquals(civilStr, expectedStr);
}

@test:Config {}
isolated function testCivilToStringWithTimeOfDay() returns Error? {
    ZoneOffset zoneOffset = {hours: 5, minutes: 30};
    TimeOfDay timeOfDay = {
        year: 2021,
        month: 3,
        day: 5,
        hour: 0,
        minute: 33,
        second: 28.839564,
        utcOffset: zoneOffset
    };
    Civil civil = {
        year: timeOfDay?.year ?: 0,
        month: timeOfDay?.month ?: 0,
        day: timeOfDay?.day ?: 0,
        hour: timeOfDay.hour,
        minute: timeOfDay.minute,
        second: timeOfDay?.second ?: 0,
        timeAbbrev: "Asia/Colombo",
        utcOffset: zoneOffset
    };
    string civilStr = check civilToString(civil);
    string expectedStr = "2021-03-05T00:33:28.839564+05:30";
    test:assertEquals(civilStr, expectedStr);
}

@test:Config {}
isolated function testCivilToStringWithTimeAbbreviation() returns Error? {
    Civil civil = {
        year: 2021,
        month: 4,
        day: 13,
        hour: 4,
        minute: 33,
        timeAbbrev: "Asia/Colombo"
    };
    string civilStr = check civilToString(civil);
    string expectedStr = "2021-04-13T04:33+05:30[Asia/Colombo]";
    test:assertEquals(civilStr, expectedStr);
}

@test:Config {}
isolated function testCivilToStringWithInvalidInput() {
    ZoneOffset zoneOffset = {hours: 5, minutes: 30};
    Civil civil = {
        year: 2021,
        month: 3,
        day: 5,
        hour: 45,
        minute: 33,
        second: 28.839564,
        timeAbbrev: "Asia/Colombo",
        utcOffset: zoneOffset
    };
    string|Error err = civilToString(civil);
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(), "Invalid value for HourOfDay (valid values 0 - 23): 45");
}

@test:Config {}
isolated function testUtcToEmailString() returns Error? {
    Utc utc = check utcFromString("2007-12-03T10:15:30.00Z");
    test:assertEquals(utcToEmailString(utc, "GMT"), "Mon, 3 Dec 2007 10:15:30 GMT");
}

@test:Config {}
isolated function testUtcToEmailStringWithZ() returns Error? {
    Utc utc = check utcFromString("2007-12-03T10:15:30.00Z");
    test:assertEquals(utcToEmailString(utc, "Z"), "Mon, 3 Dec 2007 10:15:30 Z");
}

@test:Config {}
isolated function testCivilFromEmailString() returns Error? {
    string dateString = "Wed, 10 Mar 2021 19:51:55 -0800 (PST)";
    ZoneOffset zoneOffset = {hours: -8, minutes: 0};
    Civil expectedCivil = {
        year: 2021,
        month: 3,
        day: 10,
        hour: 19,
        minute: 51,
        second: 55,
        timeAbbrev: "America/Los_Angeles",
        utcOffset: zoneOffset,
        dayOfWeek: WEDNESDAY
    };
    Civil civil = check civilFromEmailString(dateString);
    test:assertEquals(civil, expectedCivil);
}

@test:Config {}
isolated function testCivilFromEmailStringWithInvalidInput() {
    string dateString = "Wed, 10 2021 19:51:55 -0800 (PST)";
    Civil|Error err = civilFromEmailString(dateString);
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(), "Text 'Wed, 10 2021 19:51:55 -0800 (PST)' could not be parsed at index 8");
}

@test:Config {}
isolated function testCivilToEmailString() returns Error? {
    string expectedString = "Wed, 10 Mar 2021 19:51:55 -0800 (PST)";
    ZoneOffset zoneOffset = {hours: 8, minutes: 0};
    Civil civil = {
        year: 2021,
        month: 3,
        day: 10,
        hour: 19,
        minute: 51,
        second: 55,
        timeAbbrev: "America/Los_Angeles",
        utcOffset: zoneOffset
    };
    string emailString = check civilToEmailString(civil, ZONE_OFFSET_WITH_TIME_ABBREV_COMMENT);
    test:assertEquals(emailString, expectedString);
}

@test:Config {}
isolated function testCivilToEmailStringWithZonePreference() returns Error? {
    string expectedString = "Wed, 10 Mar 2021 19:51:55 -0820";
    ZoneOffset zoneOffset = {hours: -8, minutes: -20};
    Civil civil = {
        year: 2021,
        month: 3,
        day: 10,
        hour: 19,
        minute: 51,
        second: 55,
        timeAbbrev: "America/Los_Angeles",
        utcOffset: zoneOffset
    };
    string emailString = check civilToEmailString(civil, PREFER_ZONE_OFFSET);
    test:assertEquals(emailString, expectedString);
}

@test:Config {}
isolated function testCivilToEmailStringWithIncorrectInput() {
    ZoneOffset zoneOffset = {hours: -8, minutes: -20};
    Civil civil = {
        year: 2021,
        month: 4,
        day: 13,
        hour: 4,
        minute: 70,
        timeAbbrev: "Asia/Colombo",
        utcOffset: zoneOffset
    };
    string|Error err = civilToEmailString(civil, PREFER_ZONE_OFFSET);
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(), "Invalid value for MinuteOfHour (valid values 0 - 59): 70");
}

@test:Config {}
isolated function testCivilToEmailStringWithoutZoneOffset() {
    Civil civil = {
        year: 2021,
        month: 4,
        day: 13,
        hour: 4,
        minute: 70,
        timeAbbrev: "Asia/Colombo"
    };
    string|Error err = civilToEmailString(civil, PREFER_ZONE_OFFSET);
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(), "civilTime.utcOffset must not be null with time:PREFER_ZONE_OFFSET");
}

@test:Config {}
isolated function testCivilToEmailStringWithInvalidInput() {
    ZoneOffset zoneOffset = {hours: 8, minutes: 0};
    Civil civil = {
        year: 2021,
        month: 30, // Invalid month
        day: 10,
        hour: 19,
        minute: 51,
        second: 55,
        timeAbbrev: "America/Los_Angeles",
        utcOffset: zoneOffset
    };
    string|Error err = civilToEmailString(civil, ZONE_OFFSET_WITH_TIME_ABBREV_COMMENT);
    test:assertTrue(err is Error);
    test:assertEquals((<Error>err).message(), "Invalid value for MonthOfYear (valid values 1 - 12): 30");
}

@test:Config {}
isolated function testLoadSystemZone() returns Error? {
    _ = check loadSystemZone();
    //final Zone systemZone = check loadSystemZone();
    //test:assertTrue(systemZone.fixedOffset() is ()); // Cannot test this extensively since this may change in different environments (or docker images).
}

@test:Config {}
isolated function testGetZone() returns Error? {
    Zone? systemZone1 = getZone("Asia/Colombo");
    test:assertTrue(systemZone1 is Zone);
    test:assertTrue((<Zone>systemZone1).fixedOffset() is ());

    Zone? systemZone2 = getZone("Greenwich");
    test:assertTrue(systemZone2 is Zone);
    ZoneOffset? zoneOffset1 = (<Zone>systemZone2).fixedOffset();
    test:assertTrue(zoneOffset1 is ZoneOffset);
    test:assertEquals(<ZoneOffset>zoneOffset1, {hours: 0, minutes: 0});

    Zone? systemZone3 = getZone("Etc/GMT-9");
    test:assertTrue(systemZone3 is Zone);
    ZoneOffset? zoneOffset2 = (<Zone>systemZone3).fixedOffset();
    test:assertTrue(zoneOffset2 is ZoneOffset);
    test:assertEquals(<ZoneOffset>zoneOffset2, {hours: 9, minutes: 0});
}

@test:Config {
    dataProvider: dataProviderInvalidZoneIds
}
isolated function testGetZoneWithInvalidZoneId(string zoneId) {
    test:assertTrue(getZone(zoneId) is ());
}

@test:Config {
    dataProvider: dataProviderInvalidZoneIds
}
isolated function testTimeZoneInitWithInvalidZoneId(string zoneId) {
    TimeZone|Error timeZone = new (zoneId);
    if timeZone is TimeZone {
        test:assertFail(string `Expected an error for zone ID '${zoneId}'`);
    }
    test:assertTrue(timeZone is FormatError);
    test:assertTrue(timeZone.message().startsWith(string `Invalid zone ID '${zoneId}': `), timeZone.message());
}

isolated function dataProviderInvalidZoneIds() returns [string][] {
    return [["Europe/Berln"], ["+20:00"], ["+04:61"], [""]];
}

@test:Config {}
isolated function testTimeZoneInitWithUnknownRegion() {
    TimeZone|Error timeZone = new ("Europe/Berln");
    if timeZone is TimeZone {
        test:assertFail("Expected an error for zone ID 'Europe/Berln'");
    }
    test:assertEquals(timeZone.message(), "Invalid zone ID 'Europe/Berln': unknown time-zone region");
}

@test:Config {}
isolated function testZoneUtcFromCivil() returns Error? {
    Civil civil = {
        year: 2021,
        month: 3,
        day: 10,
        hour: 19,
        minute: 51,
        second: 55,
        timeAbbrev: "America/Los_Angeles"
    };
    Zone? zone = getZone("Etc/GMT-9");
    test:assertTrue(zone is Zone);
    test:assertEquals(check (<Zone>zone).utcFromCivil(civil), <Utc>[1615434715, 0]);
}

@test:Config {}
isolated function testZoneUtcFromCivilWithoutTimeAbbrev() returns Error? {
    Civil civil = {
        year: 2021,
        month: 3,
        day: 10,
        hour: 19,
        minute: 51,
        second: 55
    };
    Zone? zone = getZone("Etc/GMT-9");
    test:assertTrue(zone is Zone);
    Utc utc = check (<Zone>zone).utcFromCivil(civil);
    test:assertEquals(utcToString(utc), "2021-03-10T10:51:55Z");
}

@test:Config {}
isolated function testZoneUtcToCivil1() returns Error? {
    Utc utc = check utcFromString("2007-12-03T10:15:30.00Z");
    Civil civil = {
        year: 2007,
        month: 12,
        day: 3,
        hour: 19,
        minute: 15,
        second: 30,
        timeAbbrev: "Etc/GMT-9",
        dayOfWeek: 1
    };
    Zone? zone = getZone("Etc/GMT-9");
    test:assertTrue(zone is Zone);
    test:assertEquals((<Zone>zone).utcToCivil(utc), civil);
}

@test:Config {}
isolated function testZoneUtcToCivil2() returns Error? {
    Utc utc = check utcFromString("2007-12-03T10:15:30.00Z");
    Civil civil = {
        year: 2007,
        month: 12,
        day: 3,
        hour: 15,
        minute: 45,
        second: 30,
        timeAbbrev: "Asia/Colombo",
        dayOfWeek: 1
    };
    Zone? zone = getZone("Asia/Colombo");
    test:assertTrue(zone is Zone);
    test:assertEquals((<Zone>zone).utcToCivil(utc), civil);
}

@test:Config {}
isolated function testZoneToEmailStringConversion() returns Error? {
    Zone? systemZone = getZone("Asia/Colombo");
    test:assertTrue(systemZone is Zone);
    Civil civil = (<Zone>systemZone).utcToCivil(check utcFromString("2007-12-03T10:15:30.00Z"));
    test:assertEquals(civilToEmailString(civil, PREFER_TIME_ABBREV), "Mon, 3 Dec 2007 15:45:30 +0530 (IST)");
}

@test:Config {}
isolated function testZoneToEmailStringConversionWithIncorrectArgument() returns Error? {
    Zone? systemZone = getZone("Asia/Colombo");
    test:assertTrue(systemZone is Zone);
    Civil civil = (<Zone>systemZone).utcToCivil(check utcFromString("2007-12-03T10:15:30.00Z"));

    string|Error err1 = civilToEmailString(civil, PREFER_ZONE_OFFSET);
    test:assertTrue(err1 is Error);
    test:assertEquals((<Error>err1).message(), "civilTime.utcOffset must not be null with time:PREFER_ZONE_OFFSET");

    string|Error err2 = civilToEmailString(civil, ZONE_OFFSET_WITH_TIME_ABBREV_COMMENT);
    test:assertTrue(err2 is Error);
    test:assertEquals((<Error>err2).message(), "civilTime.utcOffset must not be null with time:ZONE_OFFSET_WITH_TIME_ABBREV_COMMENT");
}

@test:Config {}
isolated function testGmtToEmailStringConversion() returns Error? {
    Utc utc = check utcFromString("2007-12-03T10:15:30.00Z");
    Utc utc2 = check utcFromString("2007-12-03T10:15:30.00+05:30");
    Civil civil = check civilFromString("2007-12-03T10:15:30.00+00:00");

    test:assertEquals(utcToEmailString(utc, "Z"), "Mon, 3 Dec 2007 10:15:30 Z");
    test:assertEquals(utcToEmailString(utc2, "0"), "Mon, 3 Dec 2007 04:45:30 +0000");
    test:assertEquals(utcToEmailString(utc), "Mon, 3 Dec 2007 10:15:30 +0000");
    test:assertEquals(civilToEmailString(civil, PREFER_TIME_ABBREV), "Mon, 3 Dec 2007 10:15:30 +0000 (Z)");
    test:assertEquals(civilToEmailString(utcToCivil(utc), PREFER_TIME_ABBREV), "Mon, 3 Dec 2007 10:15:30 +0000 (Z)");
}

@test:Config {enable: true}
isolated function testUtcFromCivilWithEmptyTimeOffset() returns Error? {
    Utc expectedUtc = check utcFromString("2021-04-12T23:20:50.520Z");
    Civil civil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52,
        timeAbbrev: "Z"
    };
    Utc utc = check utcFromCivil(civil);
    test:assertEquals(utc, expectedUtc);
}

@test:Config {enable: true}
isolated function testCivilToStringWithEmptyTimeOffset() returns Error? {
    Civil civil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52,
        timeAbbrev: "Z"
    };
    string civilString = check civilToString(civil);
    test:assertEquals(civilString, "2021-04-12T23:20:50.520Z");
}

@test:Config {enable: true}
isolated function testUtcFromCivilWithEmptyTimeOffsetNegative() returns Error? {
    Civil civil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52,
        timeAbbrev: "Asia/Colombo"
    };
    Utc|error utc = utcFromCivil(civil);
    if utc is error {
        test:assertEquals(utc.message(), "civilTime.utcOffset must not be null");
    } else {
        test:assertFail("utc should be error");
    }
}

isolated function testUtcFromCivilWithEmptyTimeOffsetAndAbbreviation() returns Error? {
    Civil civil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52
    };
    Utc|error utc = utcFromCivil(civil);
    if utc is error {
        test:assertEquals(utc.message(), "civilTime.utcOffset must not be null");
    } else {
        test:assertFail("utc should be error");
    }
}

@test:Config {enable: true}
isolated function testCivilToStringWithEmptyTimeOffsetAndAbbreviation() returns Error? {
    Civil civil = {
        year: 2021,
        month: 4,
        day: 12,
        hour: 23,
        minute: 20,
        second: 50.52
    };
    string|error civilString = civilToString(civil);
    if civilString is error {
        test:assertEquals(civilString.message(), "the civil value should have either `utcOffset` or `timeAbbrev`");
    } else {
        test:assertFail("civilString should be error");
    }
}

@test:Config {enable: true}
isolated function testRepeatedUtcToCivilConversion() returns Error? {
    Utc utc = utcNow();
    Civil civil = utcToCivil(utc);
    Utc utc2 = check utcFromCivil(civil);
    test:assertEquals(utc, utc2);
}

@test:Config {
    groups: ["duration"],
    dataProvider: dataProviderCivilAddDuration
}
isolated function testCivilAddDuration(string civilString, Duration duration, string expectedResult) returns Error? {
    Civil actualResult = check civilAddDuration(check civilFromString(civilString), duration);
    test:assertEquals(civilToString(actualResult), expectedResult);
}

isolated function dataProviderCivilAddDuration() returns [string, Duration, string][] {
    return [
        ["2025-06-02T10:30:00Z", {years: -1, months: -8, days: -5, hours: -3, minutes: -5, seconds: -6}, "2023-09-27T07:24:54Z"],
        ["2024-02-27T22:30:30.00+02:00", {years: 0, months: 0, days: 3, hours: 1, minutes: 29, seconds: 30}, "2024-03-02T00:00+02:00"],
        ["1972-12-31T23:59:59+05:30", {years: 0, months: 15, days: 30, hours: 0, minutes: 0, seconds: 1}, "1974-05-01T00:00+05:30"],
        ["2025-05-22T08:30:04.67Z", {years: -1, months: 4, days: 0, hours: -23, minutes: 5, seconds: -1}, "2024-09-21T09:35:03.670Z"]
    ];
}

@test:Config {
    groups: ["duration", "zone"],
    dataProvider: dataProviderZoneDateTimeCivilAddDuration
}
isolated function testZoneDataTimeCivilAddDuration(string zone, string civilString, Duration duration, string expectedResult) returns Error? {
    Zone? systemZone = getZone(zone);
    test:assertTrue(systemZone is Zone);
    Civil civil = check (<Zone>systemZone).civilAddDuration(check civilFromString(civilString), duration);
    test:assertEquals(civilToString(civil), expectedResult);
}

isolated function dataProviderZoneDateTimeCivilAddDuration() returns [string, string, Duration, string][] {
    return [
        ["Asia/Colombo", "2025-06-02T10:30:00+05:30", {years: -1, months: -8, days: -5, hours: -3, minutes: -5, seconds: -6}, "2023-09-27T07:24:54+05:30[Asia/Colombo]"],
        ["Greenwich", "2025-06-02T10:30:00+05:30", {years: -1, months: -8, days: -5, hours: -3, minutes: -5, seconds: -6}, "2023-09-27T01:54:54Z[Greenwich]"],
        ["Etc/GMT-9", "2025-06-02T10:30:00+05:30", {years: -1, months: -8, days: -5, hours: -3, minutes: -5, seconds: -6}, "2023-09-27T10:54:54+09:00[Etc/GMT-9]"],
        ["Asia/Colombo", "2024-02-27T22:30:30.00+02:00", {years: 0, months: 0, days: 3, hours: 1, minutes: 29, seconds: 30}, "2024-03-02T03:30+05:30[Asia/Colombo]"],
        ["Asia/Tokyo", "2025-05-22T08:30:04.67Z", {years: 1, months: -4, days: 3, hours: 25, minutes: -5, seconds: 111}, "2026-01-26T18:26:55.670+09:00[Asia/Tokyo]"],
        ["Asia/Colombo", "2025-05-22T08:30:04.67Z", {years: 1, months: -12, days: 1, hours: -24, minutes: 1, seconds: -60}, "2025-05-22T14:00:04.670+05:30[Asia/Colombo]"]
    ];
}

@test:Config {
    groups: ["duration"],
    dataProvider: dataProviderCivilRecordAddDuration
}
isolated function testCivilRecordAddDuration(Civil civilString, Duration duration, string expectedResult) returns Error? {
    Civil actualResult = check civilAddDuration(civilString, duration);
    test:assertEquals(civilToString(actualResult), expectedResult);
}

isolated function dataProviderCivilRecordAddDuration() returns [Civil, Duration, string][] {
    return [
        [{year: 2021, month: 4, day: 12, hour: 23, minute: 20, second: 50.52, timeAbbrev: "Z"}, {years: -100, months: -8, days: -5, hours: 22, minutes: 5, seconds: -6}, "1920-08-08T21:25:44.520Z"],
        [{year: 2025, month: 4, day: 23, hour: 0, minute: 20, second: 1.2, timeAbbrev: "Asia/Colombo"}, {years: 5, months: 0, days: 0, hours: 3, minutes: 8, seconds: 34}, "2030-04-23T03:28:35.200+05:30[Asia/Colombo]"],
        [{year: 2025, month: 4, day: 23, hour: 0, minute: 20, second: 1.2, utcOffset: {hours: 8, minutes: 0}}, {years: 0, months: 10, days: 5, hours: 0, minutes: 0, seconds: 0}, "2026-02-28T00:20:01.200+08:00"],
        [{year: 2025, month: 4, day: 23, hour: 0, minute: 20, second: 1.2, timeAbbrev: "America/Los_Angeles", utcOffset: {hours: 8, minutes: 0}}, {years: 0, months: 10, days: 5, hours: 0, minutes: 0, seconds: 0}, "2026-02-28T00:20:01.200+08:00"]
    ];
}

@test:Config {
    groups: ["duration", "zone"],
    dataProvider: dataProviderZoneDateTimeCivilRecordAddDuration
}
isolated function testZoneDataTimeCivilRecordAddDuration(string zone, Civil civil, Duration duration, string expectedResult) returns Error? {
    Zone? systemZone = getZone(zone);
    test:assertTrue(systemZone is Zone);
    Civil result = check (<Zone>systemZone).civilAddDuration(civil, duration);
    test:assertEquals(civilToString(result), expectedResult);
}

isolated function dataProviderZoneDateTimeCivilRecordAddDuration() returns [string, Civil, Duration, string][] {
    return [
        ["Asia/Colombo", {year: 2021, month: 4, day: 12, hour: 23, minute: 20, second: 50.52, timeAbbrev: "Z"}, {years: -11, months: -8, days: -30, hours: 22, minutes: 5, seconds: -6}, "2009-07-15T02:55:44.520+05:30[Asia/Colombo]"],
        ["Z", {year: 2025, month: 4, day: 23, hour: 0, minute: 20, second: 1.2, timeAbbrev: "Asia/Colombo"}, {years: 4, months: 7, days: 9, hours: 3, minutes: 8, seconds: 34}, "2029-12-01T21:58:35.200Z"],
        ["America/Los_Angeles", {year: 2030, month: 4, day: 23, hour: 0, minute: 20, second: 1.2, utcOffset: {hours: 8, minutes: 0}}, {years: 3, months: 10, days: 5, hours: 0, minutes: 0, seconds: 55.5}, "2034-02-27T09:20:56.700-08:00[America/Los_Angeles]"],
        ["America/Los_Angeles", {year: 2011, month: 4, day: 23, hour: 0, minute: 20, second: 1.2, timeAbbrev: "America/Los_Angeles", utcOffset: {hours: 8, minutes: 0}}, {years: 0, months: 10, days: 6, hours: 0, minutes: 0, seconds: 9.34}, "2012-02-28T09:20:10.540-08:00[America/Los_Angeles]"]
    ];
}

@test:Config {
    groups: ["duration"],
    dataProvider: dataProviderInvalidCivilAddDuration
}
isolated function testInvalidCivilAddDuration(Civil civil, Duration duration, string errorMsg) returns Error? {
    Civil|Error actualResult = civilAddDuration(civil, duration);
    test:assertTrue(actualResult is Error);
    test:assertEquals((<Error>actualResult).message(), errorMsg);
}

isolated function dataProviderInvalidCivilAddDuration() returns [Civil, Duration, string][] {
    return [
        [{year: 2021, month: 4, day: 12, hour: 23, minute: 20, second: 50.52}, {years: -25, months: 0, days: 0, hours: 0, minutes: 0, seconds: 0}, "The civil value should have either `utcOffset` or `timeAbbrev`"],
        [{year: 2021, month: 4, day: 12, hour: 23, minute: 20, second: 50.52, timeAbbrev: "Colombo"}, {years: -25, months: 0, days: 0, hours: 0, minutes: 0, seconds: 0}, "Unknown time-zone ID: Colombo"],
        [{year: 2025, month: 13, day: 23, hour: 0, minute: 20, second: 1.2, timeAbbrev: "America/Los_Angeles", utcOffset: {hours: 8, minutes: 0}}, {years: 0, months: 10, days: 5, hours: 0, minutes: 0, seconds: 0}, "Invalid value for MonthOfYear (valid values 1 - 12): 13"]
    ];
}

@test:Config {
    groups: ["duration", "zone"],
    dataProvider: dataProviderInvalidZoneDateTimeCivilAddDuration
}
isolated function testInvalidZoneDataTimeCivilAddDuration(string zone, Civil civil, Duration duration, string errorMsg) returns Error? {
    Zone? systemZone = getZone(zone);
    test:assertTrue(systemZone is Zone);
    Civil|Error result = (<Zone>systemZone).civilAddDuration(civil, duration);
    test:assertTrue(result is Error);
    test:assertEquals((<Error>result).message(), errorMsg);
}

isolated function dataProviderInvalidZoneDateTimeCivilAddDuration() returns [string, Civil, Duration, string][] {
    return [
        ["Asia/Colombo", {year: 2021, month: 4, day: 12, hour: 23, minute: 20, second: 50.52, timeAbbrev: "Colombo"}, {years: -1, months: -8, days: -5, hours: -3, minutes: -5, seconds: -6}, "Unknown time-zone ID: Colombo"],
        ["Asia/Colombo", {year: 2021, month: 4, day: 12, hour: 23, minute: 20, second: 50.52}, {years: -25, months: 0, days: 0, hours: 0, minutes: 0, seconds: 0}, "The civil value should have either `utcOffset` or `timeAbbrev`"],
        ["Asia/Colombo", {year: 2025, month: 13, day: 23, hour: 0, minute: 20, second: 1.2, timeAbbrev: "America/Los_Angeles", utcOffset: {hours: 8, minutes: 0}}, {years: 0, months: 10, days: 5, hours: 0, minutes: 0, seconds: 0}, "Invalid value for MonthOfYear (valid values 1 - 12): 13"]
    ];
}

@test:Config {
    dataProvider: dataProviderOutOfIntRangeDates
}
isolated function testDateValidateWithOutOfIntRangeFields(Date date, string errorMsg) {
    Error? result = dateValidate(date);
    if result is () {
        test:assertFail(string `Expected an error for date ${date.toString()}`);
    }
    test:assertTrue(result is FormatError);
    test:assertEquals(result.message(), errorMsg);
}

isolated function dataProviderOutOfIntRangeDates() returns [Date, string][] {
    return [
        [{year: 9999999999, month: 1, day: 1}, "Invalid value for Year (valid values -999999999 - 999999999): 9999999999"],
        [{year: 2025, month: 4294967297, day: 1}, "Invalid value for MonthOfYear (valid values 1 - 12): 4294967297"],
        [{year: 2025, month: 1, day: -4294967295}, "Invalid value for DayOfMonth (valid values 1 - 28/31): -4294967295"]
    ];
}

@test:Config {
    groups: ["zone"],
    dataProvider: dataProviderInvalidCivilForZoneUtcFromCivil
}
isolated function testZoneUtcFromCivilWithInvalidCivil(Civil civil) returns Error? {
    TimeZone zone = check new ("Asia/Colombo");
    Utc|Error result = zone.utcFromCivil(civil);
    if result is Utc {
        test:assertFail(string `Expected an error for civil ${civil.toString()}`);
    }
    test:assertTrue(result is FormatError);
    test:assertNotEquals(result.message(), "");
}

isolated function dataProviderInvalidCivilForZoneUtcFromCivil() returns [Civil][] {
    return [
        [{year: 2025, month: 4, day: 25, hour: 1, minute: 0, timeAbbrev: "Asia/Colmbo"}],
        [{year: 2025, month: 2, day: 30, hour: 1, minute: 0, timeAbbrev: "Asia/Colombo"}],
        [{year: 2025, month: 13, day: 1, hour: 1, minute: 0, timeAbbrev: "Asia/Colombo"}],
        [{year: 2025, month: 2, day: 3, hour: 1, minute: 0, timeAbbrev: ""}]
    ];
}

@test:Config {
    dataProvider: dataProviderUtcWithFractionOutsideUnitRange
}
isolated function testUtcWithFractionOutsideUnitRange(Utc utc, string expected) {
    test:assertEquals(utcToString(utc), expected);
}

isolated function dataProviderUtcWithFractionOutsideUnitRange() returns [Utc, string][] {
    return [
        [[0, 5.0], "1970-01-01T00:00:05Z"],
        [[0, 2.5], "1970-01-01T00:00:02.500Z"],
        [[0, 1.5], "1970-01-01T00:00:01.500Z"],
        [[10, -0.5], "1970-01-01T00:00:09.500Z"],
        [[0, 3000000000.25], "2065-01-24T05:20:00.250Z"]
    ];
}

@test:Config {
    dataProvider: dataProviderUtcDiffSeconds
}
isolated function testUtcDiffSecondsAcrossIntRange(Utc utc1, Utc utc2, decimal expected) {
    test:assertEquals(utcDiffSeconds(utc1, utc2), expected);
}

isolated function dataProviderUtcDiffSeconds() returns [Utc, Utc, decimal][] {
    return [
        [[9223372036854775807, 0], [0, 0], 9223372036854775807],
        [[9223372036854775807, 0], [-9223372036854775807, 0], 18446744073709551614d],
        [[1, 0.2], [0, 0.7], 0.5],
        [[0, 0.7], [1, 0.2], -0.5],
        [[0, 0.1234567891], [0, 0], 0.123456789],
        [[9223372036854775807, 1.5], [9223372036854775807, 0.5], 1],
        [[int:MIN_VALUE, -0.5], [int:MIN_VALUE, 0], -0.5]
    ];
}

@test:Config {
    dataProvider: dataProviderUtcOutsideSupportedRange
}
isolated function testUtcConversionsOutsideSupportedRangePanicWithTimeError(Utc utc) returns Error? {
    TimeZone zone = check new ("Asia/Colombo");
    string utcText = string `UTC value [${utc[0]}, ${utc[1]}] is outside the supported range, `;
    [string|Civil|error, string][] results = [
        [trap utcToString(utc), "from year -1000000000 to year 1000000000"],
        [trap utcToCivil(utc), "from year -999999999 to year 999999999"],
        [trap zone.utcToCivil(utc), "from year -999999999 to year 999999999"],
        [trap utcToEmailString(utc), "from year 0 to year 9999"]
    ];
    foreach [string|Civil|error, string] [result, supportedYears] in results {
        if result !is error {
            test:assertFail("Expected a panic");
        }
        test:assertTrue(result is FormatError);
        test:assertEquals(result.message(), utcText + supportedYears);
    }
}

isolated function dataProviderUtcOutsideSupportedRange() returns [Utc][] {
    return [[[9223372036854775807, 0]], [[9223372036854775807, 1.5]]];
}

@test:Config {}
isolated function testUtcConversionsAtTheirRangeLimits() returns Error? {
    Utc instantMax = [31556889864403199, 0];
    test:assertEquals(utcToString(instantMax), "+1000000000-12-31T23:59:59Z");
    Civil|error civil = trap utcToCivil(instantMax);
    if civil !is error {
        test:assertFail("Expected a panic beyond the date-time range");
    }
    test:assertEquals(civil.message(), "UTC value [31556889864403199, 0] is outside the supported range, " +
            "from year -999999999 to year 999999999");
    Utc year10000 = [253402300800, 0];
    test:assertEquals(utcToString(year10000), "+10000-01-01T00:00:00Z");
    string|error email = trap utcToEmailString(year10000);
    if email !is error {
        test:assertFail("Expected a panic beyond year 9999");
    }
    test:assertEquals(email.message(), "UTC value [253402300800, 0] is outside the supported range, " +
            "from year 0 to year 9999");
    test:assertEquals(utcToEmailString([253402300799, 0]), "Fri, 31 Dec 9999 23:59:59 +0000");
}

@test:Config {
    dataProvider: dataProviderCivilWithOutOfIntRangeFields
}
isolated function testCivilConversionsWithOutOfIntRangeFields(Civil civil, string errorMsg) {
    string|Error civilString = civilToString(civil);
    if civilString is string {
        test:assertFail(string `Expected an error from civilToString, found '${civilString}'`);
    }
    test:assertEquals(civilString.message(), errorMsg);
    Utc|Error utc = utcFromCivil(civil);
    if utc is Utc {
        test:assertFail(string `Expected an error from utcFromCivil, found '${utc.toString()}'`);
    }
    test:assertEquals(utc.message(), errorMsg);
}

isolated function dataProviderCivilWithOutOfIntRangeFields() returns [Civil, string][] {
    return [
        [{year: 4294969321, month: 1, day: 1, hour: 0, minute: 0, utcOffset: {hours: 0}}, "Invalid value for Year (valid values -999999999 - 999999999): 4294969321"],
        [{year: 2025, month: 4294967297, day: 1, hour: 0, minute: 0, utcOffset: {hours: 0}}, "Invalid value for MonthOfYear (valid values 1 - 12): 4294967297"],
        [{year: 2025, month: 1, day: 1, hour: 4294967296, minute: 0, utcOffset: {hours: 0}}, "Invalid value for HourOfDay (valid values 0 - 23): 4294967296"],
        [{year: 2025, month: 1, day: 1, hour: 0, minute: 0, second: 4294967326.5, utcOffset: {hours: 0}}, "Invalid value for SecondOfMinute (valid values 0 - 59): 4294967326"],
        [{year: 2025, month: 1, day: 1, hour: 0, minute: 0, second: 1e30, utcOffset: {hours: 0}}, "Invalid value for SecondOfMinute: 1000000000000000000000000000000"],
        [{year: 2025, month: 1, day: 1, hour: 0, minute: 0, utcOffset: {hours: 4294967296}}, "Zone offset hours not in valid range: value 4294967296"],
        [{year: 2025, month: 1, day: 1, hour: 0, minute: 0, utcOffset: {hours: 0, minutes: -4294967296}}, "Zone offset minutes not in valid range: value -4294967296"],
        [{year: 2025, month: 1, day: 1, hour: 0, minute: 0, utcOffset: {hours: 0, minutes: 0, seconds: 1e30}}, "Zone offset seconds not in valid range: value 1000000000000000000000000000000"]
    ];
}

@test:Config {
    groups: ["duration"],
    dataProvider: dataProviderOutOfRangeDurations
}
isolated function testCivilAddDurationWithOutOfRangeDuration(Duration duration, string errorMsg) returns Error? {
    Civil civil = check civilFromString("2025-04-25T10:15:30.00Z");
    Civil|Error result = civilAddDuration(civil, duration);
    if result is Civil {
        test:assertFail(string `Expected an error, found ${result.toString()}`);
    }
    test:assertEquals(result.message(), errorMsg);
    TimeZone zone = check new ("Asia/Colombo");
    Civil|Error zoneResult = zone.civilAddDuration(civil, duration);
    if zoneResult is Civil {
        test:assertFail(string `Expected an error, found ${zoneResult.toString()}`);
    }
    test:assertEquals(zoneResult.message(), errorMsg);
}

isolated function dataProviderOutOfRangeDurations() returns [Duration, string][] {
    return [
        [{years: 4294967296}, "Invalid value for Year (valid values -999999999 - 999999999): 4294969321"],
        [{years: 9223372036854775807}, "Duration is out of range"],
        [{hours: 9223372036854775807}, "Duration is out of range"],
        [{seconds: 1e20}, "Duration seconds is out of range: 100000000000000000000"]
    ];
}

@test:Config {
    groups: ["duration"],
    dataProvider: dataProviderDurationsBeyondIntRange
}
isolated function testCivilAddDurationBeyondIntRange(Duration duration, decimal expectedSeconds) returns Error? {
    Civil civil = check civilFromString("2025-04-25T10:15:30Z");
    Utc expected = utcAddSeconds(check utcFromCivil(civil), expectedSeconds);
    test:assertEquals(check utcFromCivil(check civilAddDuration(civil, duration)), expected);
}

isolated function dataProviderDurationsBeyondIntRange() returns [Duration, decimal][] {
    return [
        [{seconds: 3000000000.5}, 3000000000.5],
        [{minutes: 2147483648}, 128849018880],
        [{days: 2147483648}, 185542587187200]
    ];
}

@test:Config {
    groups: ["duration", "zone", "dst"]
}
isolated function testZoneCivilAddDurationAcrossDstGapResolvesOnce() returns Error? {
    TimeZone zone = check new ("America/New_York");
    Civil civil = {year: 2025, month: 2, day: 9, hour: 2, minute: 30, timeAbbrev: "America/New_York"};
    Civil result = check zone.civilAddDuration(civil, {months: 1, days: 1});
    test:assertEquals(check civilToString(result), "2025-03-10T02:30-04:00[America/New_York]");
}

@test:Config {
    groups: ["duration"],
    dataProvider: dataProviderCancellingDurations
}
isolated function testCivilAddDurationWithCancellingParts(Duration duration) returns Error? {
    Civil civil = check civilFromString("2025-04-25T10:15:30Z");
    Civil result = check civilAddDuration(civil, duration);
    test:assertEquals(check utcFromCivil(result), check utcFromCivil(civil));
}

isolated function dataProviderCancellingDurations() returns [Duration][] {
    return [
        [{hours: 3000000000000000, minutes: -180000000000000000}],
        [{years: 768614336404564650, months: -9223372036854775800}]
    ];
}

@test:Config {
    groups: ["duration"]
}
isolated function testCivilAddDurationWithOutOfRangeTimeTotal() returns Error? {
    Civil civil = check civilFromString("2025-04-25T10:15:30Z");
    Civil|Error result = civilAddDuration(civil, {hours: 9223372036854775807, minutes: 9223372036854775807});
    if result is Civil {
        test:assertFail(string `Expected an error, found ${result.toString()}`);
    }
    test:assertEquals(result.message(), "Duration is out of range");
}

@test:Config {
    dataProvider: dataProviderSecondsRoundedToNanos
}
isolated function testCivilSecondsRoundToNanos(Civil civil, string expected) returns Error? {
    test:assertEquals(check civilToString(civil), expected);
}

isolated function dataProviderSecondsRoundedToNanos() returns [Civil, string][] {
    return [
        [{year: 2025, month: 1, day: 1, hour: 0, minute: 0, second: 10.9999999996, utcOffset: {hours: 0}}, "2025-01-01T00:00:11Z"],
        [{year: 2025, month: 1, day: 1, hour: 0, minute: 0, second: 10.9999999994, utcOffset: {hours: 0}}, "2025-01-01T00:00:10.999999999Z"],
        [{year: 2025, month: 1, day: 1, hour: 0, minute: 0, second: 10.9999999996, timeAbbrev: "Asia/Colombo"}, "2025-01-01T00:00:11+05:30[Asia/Colombo]"]
    ];
}

@test:Config {
    groups: ["duration"],
    dataProvider: dataProviderDurationsWithWeeks
}
isolated function testCivilAddDurationWithWeeks(Duration duration, string expected) returns Error? {
    Civil civil = check civilFromString("2025-04-25T10:15:30Z");
    test:assertEquals(check civilToString(check civilAddDuration(civil, duration)), expected);
    TimeZone zone = check new ("Asia/Colombo");
    Civil zoneResult = check zone.civilAddDuration(civil, duration);
    test:assertEquals(utcToString(check zone.utcFromCivil(zoneResult)), expected);
}

isolated function dataProviderDurationsWithWeeks() returns [Duration, string][] {
    return [
        [{weeks: 2}, "2025-05-09T10:15:30Z"],
        [{weeks: 1, days: 1}, "2025-05-03T10:15:30Z"],
        [{weeks: -1}, "2025-04-18T10:15:30Z"]
    ];
}

@test:Config {
    groups: ["duration"]
}
isolated function testCivilAddDurationWithOverflowingWeeks() returns Error? {
    Civil civil = check civilFromString("2025-04-25T10:15:30Z");
    TimeZone zone = check new ("Asia/Colombo");
    (Civil|Error)[] results = [civilAddDuration(civil, {weeks: int:MAX_VALUE}),
        zone.civilAddDuration(civil, {weeks: int:MAX_VALUE})];
    foreach Civil|Error result in results {
        if result is Civil {
            test:assertFail(string `Expected an error, found ${result.toString()}`);
        }
        test:assertEquals(result.message(), "Duration is out of range");
    }
}

@test:Config {
    groups: ["duration"]
}
isolated function testCivilAddDurationWithWeeksBeyondIntRange() returns Error? {
    Civil civil = check civilFromString("2025-04-25T10:15:30Z");
    Duration weeks = {weeks: 613566757};
    Duration days = {days: 4294967299};
    Civil result = check civilAddDuration(civil, weeks);
    test:assertEquals(result, check civilAddDuration(civil, days));
    test:assertNotEquals(result.year, 2025);
    TimeZone zone = check new ("Asia/Colombo");
    test:assertEquals(check zone.civilAddDuration(civil, weeks), check zone.civilAddDuration(civil, days));
}

@test:Config {
    dataProvider: dataProviderEquivalentRfc3339Strings
}
isolated function testCivilFromStringWithEquivalentForms(string dateString, Civil expectedCivil) returns Error? {
    test:assertEquals(check civilFromString(dateString), expectedCivil);
}

isolated function dataProviderEquivalentRfc3339Strings() returns [string, Civil][] {
    Civil expected = {year: 2025, month: 4, day: 25, hour: 10, minute: 15, second: 30, timeAbbrev: "Z",
        utcOffset: {hours: 0, minutes: 0}, dayOfWeek: FRIDAY};
    return [
        ["2025-04-25T10:15:30Z", expected],
        ["2025-04-25T10:15:30.00Z", expected],
        ["2025-04-25t10:15:30z", expected],
        ["2025-04-25t10:15:30.00z", expected],
        ["2025-04-25T10:15:30+00:00", expected]
    ];
}

@test:Config {
    dataProvider: dataProviderIsoStringsWithoutSeconds
}
isolated function testCivilFromStringWithoutSecondsOmitsSecond(string dateString, Civil expectedCivil)
        returns Error? {
    test:assertEquals(check civilFromString(dateString), expectedCivil);
}

// RFC 3339 requires seconds; these ISO 8601 forms are accepted because the parser is lenient.
isolated function dataProviderIsoStringsWithoutSeconds() returns [string, Civil][] {
    return [
        ["2025-04-25T10:15Z", {year: 2025, month: 4, day: 25, hour: 10, minute: 15, timeAbbrev: "Z",
            utcOffset: {hours: 0, minutes: 0}, dayOfWeek: FRIDAY}],
        ["2025-04-25t10:15z", {year: 2025, month: 4, day: 25, hour: 10, minute: 15, timeAbbrev: "Z",
            utcOffset: {hours: 0, minutes: 0}, dayOfWeek: FRIDAY}],
        ["2025-04-25t10:15+05:30[Asia/Colombo]", {year: 2025, month: 4, day: 25, hour: 10, minute: 15,
            timeAbbrev: "Asia/Colombo", utcOffset: {hours: 5, minutes: 30}, dayOfWeek: FRIDAY}]
    ];
}

@test:Config {}
isolated function testCivilFromStringLowercaseKeepsSeconds() returns Error? {
    Civil civil = check civilFromString("2025-04-25t10:15:30z");
    test:assertEquals(check civilToString(civil), "2025-04-25T10:15:30Z");
    Civil withOffset = check civilFromString("2025-04-25t10:15:30.5-08:00");
    test:assertEquals(withOffset?.second, 30.5d);
    test:assertEquals(withOffset?.utcOffset, {hours: -8, minutes: 0});
}

@test:Config {}
isolated function testCivilFromStringFractionalZHasUtcOffset() returns Error? {
    Civil civil = check civilFromString("2025-04-25T10:15:30.00Z");
    test:assertEquals(check civilToEmailString(civil, PREFER_ZONE_OFFSET), "Fri, 25 Apr 2025 10:15:30 +0000");
}

@test:Config {
    dataProvider: dataProviderRfc5322DateTimes
}
isolated function testCivilFromEmailStringWithRfc5322Forms(string dateTimeString, string expectedUtc) returns Error? {
    Civil civil = check civilFromEmailString(dateTimeString);
    test:assertEquals(utcToString(check utcFromCivil(civil)), expectedUtc);
}

isolated function dataProviderRfc5322DateTimes() returns [string, string][] {
    return [
        ["Mon, 3 Dec 2007 10:15:30 GMT", "2007-12-03T10:15:30Z"],
        ["Mon, 3 Dec 2007 10:15:30 UT", "2007-12-03T10:15:30Z"],
        ["Mon, 3 Dec 2007 10:15:30 Z", "2007-12-03T10:15:30Z"],
        ["Mon, 03 Dec 2007 10:15:30 -0000", "2007-12-03T10:15:30Z"],
        ["Mon, 03 Dec 2007 10:15:30 EST", "2007-12-03T15:15:30Z"],
        ["Mon, 03 Dec 2007 10:15:30 pdt", "2007-12-03T17:15:30Z"],
        ["Mon, 03 Dec 2007 10:15:30 A", "2007-12-03T10:15:30Z"],
        ["3 Dec 2007 10:15:30 +0000", "2007-12-03T10:15:30Z"],
        ["Mon, 03 Dec 2007 10:15 +0530", "2007-12-03T04:45:00Z"],
        ["mon, 3 dec 2007 10:15:30 +0000", "2007-12-03T10:15:30Z"],
        ["Wed, 10 Mar 2021 19:51:55 -0800 (PST)", "2021-03-11T03:51:55Z"]
    ];
}

@test:Config {}
isolated function testCivilFromEmailStringRoundTripsUtcToEmailString() returns Error? {
    Utc utc = check utcFromString("2007-12-03T10:15:30Z");
    UtcZoneHandling[] zoneHandlings = ["0", "GMT", "UT", "Z"];
    foreach UtcZoneHandling zh in zoneHandlings {
        Civil civil = check civilFromEmailString(utcToEmailString(utc, zh));
        test:assertEquals(check utcFromCivil(civil), utc, string `Round trip failed for zone handling '${zh}'`);
    }
}

@test:Config {
    dataProvider: dataProviderInvalidRfc5322DateTimes
}
isolated function testCivilFromEmailStringWithInvalidRfc5322Forms(string dateTimeString, string parsedText,
        int? errorIndex) {
    Civil|Error result = civilFromEmailString(dateTimeString);
    if result is Civil {
        test:assertFail(string `Expected an error for '${dateTimeString}'`);
    }
    test:assertTrue(result.message().startsWith(string `Text '${parsedText}' could not be parsed`), result.message());
    if errorIndex is int {
        test:assertTrue(result.message().endsWith(string ` index ${errorIndex}`), result.message());
    }
}

isolated function dataProviderInvalidRfc5322DateTimes() returns [string, string, int?][] {
    return [
        ["Mon, 3 Dec 2007 10:15:30 J", "Mon, 3 Dec 2007 10:15:30 J", 25],
        ["Mon, 3 Dez 2007 10:15:30 GMT", "Mon, 3 Dez 2007 10:15:30 +0000", 7],
        ["Mon,  3 Dez 07 10:15:30 GMT", "Mon, 3 Dez 2007 10:15:30 +0000", 7],
        ["Tue, 3 Dec 2007 10:15:30 GMT", "Tue, 3 Dec 2007 10:15:30 +0000", ()],
        ["Tue, 3 Dec 2007 10:15:30 GMT (some long comment exceeding sixty-four characters)", "Tue, 3 Dec 2007 10:15:30 +0000", ()],
        ["Wed, 10 2021 19:51:55 -0800 (PST)", "Wed, 10 2021 19:51:55 -0800 (PST)", 8],
        ["Mon, 3 Dec 2007 10:15:30 +0000 (a (nested) comment)", "Mon, 3 Dec 2007 10:15:30 +0000 (a (nested) comment)", ()],
        ["29 Feb 2025 10:15:30 +0000", "29 Feb 2025 10:15:30 +0000", ()],
        ["Fri, 30 Feb 2025 10:15:30 GMT", "Fri, 30 Feb 2025 10:15:30 +0000", ()]
    ];
}

@test:Config {}
isolated function testCivilFromEmailStringWithConflictingZoneComment() returns Error? {
    Civil civil = check civilFromEmailString("Mon, 3 Dec 2007 10:15:30 +0000 (PST)");
    test:assertEquals(utcToString(check utcFromCivil(civil)), "2007-12-03T10:15:30Z");
    test:assertEquals(civil.timeAbbrev, "America/Los_Angeles");
}

@test:Config {
    dataProvider: dataProviderRfc5322FoldingAndObsoleteForms
}
isolated function testCivilFromEmailStringWithFoldingAndObsoleteForms(string dateTimeString, string expectedUtc)
        returns Error? {
    Civil civil = check civilFromEmailString(dateTimeString);
    test:assertEquals(utcToString(check utcFromCivil(civil)), expectedUtc);
}

isolated function dataProviderRfc5322FoldingAndObsoleteForms() returns [string, string][] {
    return [
        ["Mon,  3 Dec 2007 10:15:30 +0000", "2007-12-03T10:15:30Z"],
        ["Mon,3 Dec 2007 10:15:30 +0000", "2007-12-03T10:15:30Z"],
        ["Mon, 3 Dec\r\n 2007 10:15:30 +0000", "2007-12-03T10:15:30Z"],
        ["Mon, 3 Dec 2007 10:15:30 GMT\r\n", "2007-12-03T10:15:30Z"],
        ["Mon, 3 Dec 2007 10:15:30 GMT  (UTC)", "2007-12-03T10:15:30Z"],
        ["Mon, 3 Dec 2007 10:15:30 +0000 (added by relay)", "2007-12-03T10:15:30Z"],
        ["Mon, 3 Dec 2007 10:15:30 UT (foo)", "2007-12-03T10:15:30Z"],
        ["Mon, 3 Dec 07 10:15:30 +0000", "2007-12-03T10:15:30Z"],
        ["Fri, 3 Dec 99 10:15:30 +0000", "1999-12-03T10:15:30Z"],
        ["3 Dec 107 10:15:30 +0000", "2007-12-03T10:15:30Z"],
        ["Mon, 3 (relay) Dec 2007 10:15:30 GMT", "2007-12-03T10:15:30Z"],
        ["Mon, 3 Dec 2007 10 : 15 : 30 GMT", "2007-12-03T10:15:30Z"],
        ["(sent) Mon (day) , 3 Dec 2007 10:15 (local) +0000", "2007-12-03T10:15:00Z"],
        ["Thu, 29 Feb 2024 10:15:30 +0000", "2024-02-29T10:15:30Z"]
    ];
}

@test:Config {}
isolated function testCivilFromEmailStringRejectsLongCraftedInputQuickly() {
    string padding = " ";
    string comments = "( )";
    foreach int i in 0 ..< 17 {
        padding = padding + padding;
        comments = comments + comments;
    }
    foreach string crafted in ["1:00 A" + padding + "x", "Mon, 3 Dec 2007 10:15:30 A" + padding + "x",
            "Mon, 3" + comments + "Dec 2007 10" + comments + ":" + comments + "x"] {
        decimal startTime = monotonicNow();
        test:assertTrue(civilFromEmailString(crafted) is Error);
        test:assertTrue(monotonicNow() - startTime < 5d, "Parsing a crafted input took too long");
    }
}

@test:Config {
    groups: ["zone", "dst"],
    dataProvider: dataProviderDstOverlapInstants
}
isolated function testZoneConversionRoundTripAtDstOverlap(string instant, ZERO_OR_ONE which, string civilString,
        string emailString) returns Error? {
    TimeZone zone = check new ("Europe/Berlin");
    Utc utc = check utcFromString(instant);
    Civil civil = zone.utcToCivil(utc);
    test:assertEquals(civil?.which, which);
    test:assertEquals(check zone.utcFromCivil(civil), utc);
    string actualCivilString = check civilToString(civil);
    test:assertEquals(actualCivilString, civilString);
    test:assertEquals(check utcFromString(actualCivilString), utc);
    test:assertEquals(check civilToEmailString(civil, PREFER_TIME_ABBREV), emailString);
}

isolated function dataProviderDstOverlapInstants() returns [string, ZERO_OR_ONE, string, string][] {
    return [
        ["2025-10-26T00:30:00Z", 0, "2025-10-26T02:30+02:00[Europe/Berlin]", "Sun, 26 Oct 2025 02:30:00 +0200 (CEST)"],
        ["2025-10-26T01:30:00Z", 1, "2025-10-26T02:30+01:00[Europe/Berlin]", "Sun, 26 Oct 2025 02:30:00 +0100 (CET)"]
    ];
}

@test:Config {
    groups: ["duration", "zone", "dst"]
}
isolated function testCivilAddDurationFromLaterOccurrenceAtDstOverlap() returns Error? {
    TimeZone zone = check new ("Europe/Berlin");
    Civil civil = zone.utcToCivil(check utcFromString("2025-10-26T01:30:00Z"));
    Civil zoneResult = check zone.civilAddDuration(civil, {minutes: 10});
    test:assertEquals(check zone.utcFromCivil(zoneResult), check utcFromString("2025-10-26T01:40:00Z"));
    Civil result = check civilAddDuration(civil, {minutes: 10});
    test:assertEquals(check civilToString(result), "2025-10-26T02:40+01:00[Europe/Berlin]");
}

@test:Config {
    groups: ["zone", "dst"]
}
isolated function testWhichFieldAtDstOverlap() returns Error? {
    TimeZone zone = check new ("Europe/Berlin");
    test:assertEquals(zone.utcToCivil(check utcFromString("2025-07-01T00:30:00Z"))?.which, ());
    Civil parsed = check civilFromString("2025-10-26T02:30:00+01:00[Europe/Berlin]");
    test:assertEquals(parsed?.which, 1);
    Civil withoutWhich = {year: 2025, month: 10, day: 26, hour: 2, minute: 30, timeAbbrev: "Europe/Berlin"};
    test:assertEquals(check zone.utcFromCivil(withoutWhich), check utcFromString("2025-10-26T00:30:00Z"));
}

@test:Config {
    groups: ["zone", "dst"],
    dataProvider: dataProviderOverlapCivilWithOffsetAndAbbrev
}
isolated function testExplicitUtcOffsetSelectsOccurrenceAtDstOverlap(ZoneOffset utcOffset, ZERO_OR_ONE? which,
        string expectedUtc, string expectedEmail) returns Error? {
    TimeZone zone = check new ("Europe/Berlin");
    Civil civil = {year: 2025, month: 10, day: 26, hour: 2, minute: 30, timeAbbrev: "Europe/Berlin",
        utcOffset, which};
    test:assertEquals(utcToString(check zone.utcFromCivil(civil)), expectedUtc);
    test:assertEquals(check civilToEmailString(civil, ZONE_OFFSET_WITH_TIME_ABBREV_COMMENT), expectedEmail);
    test:assertEquals(check civilToEmailString(civil, PREFER_TIME_ABBREV), expectedEmail);
}

isolated function dataProviderOverlapCivilWithOffsetAndAbbrev() returns [ZoneOffset, ZERO_OR_ONE?, string, string][] {
    return [
        [{hours: 1}, (), "2025-10-26T01:30:00Z", "Sun, 26 Oct 2025 02:30:00 +0100 (CET)"],
        [{hours: 2}, 1, "2025-10-26T00:30:00Z", "Sun, 26 Oct 2025 02:30:00 +0200 (CEST)"],
        [{hours: 5, minutes: 30}, (), "2025-10-26T00:30:00Z", "Sun, 26 Oct 2025 02:30:00 +0200 (CEST)"],
        [{hours: 5, minutes: 30}, 1, "2025-10-26T01:30:00Z", "Sun, 26 Oct 2025 02:30:00 +0100 (CET)"],
        [{hours: 19}, (), "2025-10-26T00:30:00Z", "Sun, 26 Oct 2025 02:30:00 +0200 (CEST)"],
        [{hours: 19}, 1, "2025-10-26T01:30:00Z", "Sun, 26 Oct 2025 02:30:00 +0100 (CET)"],
        [{hours: 4294967296}, (), "2025-10-26T00:30:00Z", "Sun, 26 Oct 2025 02:30:00 +0200 (CEST)"]
    ];
}

@test:Config {
    groups: ["zone"],
    dataProvider: dataProviderLocalCivilInReceiverZone
}
isolated function testZoneUtcFromCivilUsesReceiverZoneWithoutTimeAbbrev(string zoneId, Civil civil, string expected)
        returns Error? {
    TimeZone zone = check new (zoneId);
    test:assertEquals(utcToString(check zone.utcFromCivil(civil)), expected);
}

isolated function dataProviderLocalCivilInReceiverZone() returns [string, Civil, string][] {
    return [
        ["Asia/Colombo", {year: 2025, month: 4, day: 25, hour: 10, minute: 0}, "2025-04-25T04:30:00Z"],
        ["Asia/Colombo", {year: 2025, month: 4, day: 25, hour: 10, minute: 0, second: 1.5, utcOffset: {hours: 5, minutes: 30}}, "2025-04-25T04:30:01.500Z"],
        ["Europe/Berlin", {year: 2025, month: 10, day: 26, hour: 2, minute: 30}, "2025-10-26T00:30:00Z"],
        ["Europe/Berlin", {year: 2025, month: 10, day: 26, hour: 2, minute: 30, utcOffset: {hours: 2, minutes: 0}}, "2025-10-26T00:30:00Z"],
        ["Europe/Berlin", {year: 2025, month: 10, day: 26, hour: 2, minute: 30, utcOffset: {hours: 1, minutes: 0}}, "2025-10-26T01:30:00Z"],
        ["Asia/Colombo", {year: 2025, month: 4, day: 25, hour: 10, minute: 0, timeAbbrev: "Europe/Berlin"}, "2025-04-25T08:00:00Z"],
        ["Europe/Berlin", {year: 2025, month: 10, day: 26, hour: 2, minute: 30, which: 1}, "2025-10-26T01:30:00Z"],
        ["Europe/Berlin", {year: 2025, month: 10, day: 26, hour: 2, minute: 30, which: 0}, "2025-10-26T00:30:00Z"],
        ["Europe/Berlin", {year: 2025, month: 10, day: 26, hour: 2, minute: 30, utcOffset: {hours: 2}, which: 1}, "2025-10-26T00:30:00Z"],
        ["Europe/Berlin", {year: 2025, month: 3, day: 30, hour: 2, minute: 30}, "2025-03-30T01:30:00Z"],
        ["Europe/Berlin", {year: 2025, month: 3, day: 30, hour: 2, minute: 30, which: 1}, "2025-03-30T01:30:00Z"],
        ["Asia/Colombo", {year: 2025, month: 4, day: 25, hour: 10, minute: 0, second: 10.9999999996}, "2025-04-25T04:30:11Z"]
    ];
}

@test:Config {
    groups: ["zone"],
    dataProvider: dataProviderInvalidLocalCivilInReceiverZone
}
isolated function testZoneUtcFromCivilWithInvalidLocalCivil(string zoneId, Civil civil, string errorMsg)
        returns Error? {
    TimeZone zone = check new (zoneId);
    Utc|Error result = zone.utcFromCivil(civil);
    if result is Utc {
        test:assertFail(string `Expected an error, found ${utcToString(result)}`);
    }
    test:assertTrue(result is FormatError);
    test:assertEquals(result.message(), errorMsg);
}

isolated function dataProviderInvalidLocalCivilInReceiverZone() returns [string, Civil, string][] {
    return [
        ["Asia/Colombo", {year: 2025, month: 4, day: 25, hour: 10, minute: 0, utcOffset: {hours: 1, minutes: 0}}, "UTC offset +01:00 is not valid for 2025-04-25T10:00 in Asia/Colombo"],
        ["Europe/Berlin", {year: 2025, month: 3, day: 30, hour: 2, minute: 30, utcOffset: {hours: 1, minutes: 0}}, "UTC offset +01:00 is not valid for 2025-03-30T02:30 in Europe/Berlin"],
        ["Asia/Colombo", {year: 2025, month: 2, day: 30, hour: 10, minute: 0}, "Invalid date 'FEBRUARY 30'"],
        ["Asia/Colombo", {year: 4294969321, month: 1, day: 1, hour: 0, minute: 0}, "Invalid value for Year (valid values -999999999 - 999999999): 4294969321"],
        ["Asia/Colombo", {year: 2025, month: 4, day: 25, hour: 10, minute: 0, utcOffset: {hours: 0}}, "UTC offset +00:00 is not valid for 2025-04-25T10:00 in Asia/Colombo"],
        ["Asia/Colombo", {year: 2025, month: 4, day: 25, hour: 10, minute: 0, utcOffset: {hours: 4294967296}}, "Zone offset hours not in valid range: value 4294967296"],
        ["Asia/Colombo", {year: 2025, month: 4, day: 25, hour: 10, minute: 0, second: 1e30}, "Invalid value for SecondOfMinute: 1000000000000000000000000000000"]
    ];
}
