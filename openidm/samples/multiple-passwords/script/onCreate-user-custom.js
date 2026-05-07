/*
 * Copyright 2015-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */


/*global object, historyFields, historySize */

object.fieldHistory = {}

for (var index in historyFields) {
    var field = historyFields[index];
    object.fieldHistory[field] = new Array(historySize);

    if (object[field]) {
        object.fieldHistory[field].shift();
        object.fieldHistory[field].push(openidm.hash(object[field], "SHA-256"));
    }
}

// Find the schema for the object type being created or updated.
var schema = openidm.read("schema/" + resourceName.head(2).toString());
if (schema && schema.properties && schema.properties.lastChanged) {
    object.lastChanged = { "date" : java.time.ZonedDateTime.now(java.time.ZoneOffset.UTC).toString() };
}
