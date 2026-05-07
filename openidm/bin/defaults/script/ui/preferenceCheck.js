/*
 * Copyright 2016-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

/**
 * This script will produce a boolean result based on whether or not the given source object has expressed
 * the preferences defined in the 'preferences' list variable.
 *
 * Example: ["marketing", "update"]
 */
preferences.reduce(function (result, pref) {
    return result &&
        source.preferences !== undefined &&
        source.preferences !== null &&
        source.preferences[pref] === true;
}, true);
