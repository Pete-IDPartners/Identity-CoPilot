/*
 * Copyright 2015-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

/*global addPolicy, request, openidm */

addPolicy({
    "policyId" : "is-new",
    "policyExec" : "isNew",
    "policyRequirements" : ["IS_NEW"],
    "clientValidation": false,
    "validateOnlyIfPresent": true
});

function isNew(fullObject, value, params, property) {
    var historyLength, fieldHistory, currentObject, lastFieldValues, i;

    // Don't enforce this policy if the resource is not a managed object or ends with "/*",
    // which indicates that this is a create with a server-supplied id
    if (!request.resourcePath || !request.resourcePath.match('^managed\\/.*\\/(.{2,}|([^\\*]))$')) {
        return [];
    }

    // Read the resource
    currentObject = openidm.read(request.resourcePath);

    // Don't enforce this policy if the resource being evaluated wasn't found. Happens in the case of a create with a
    // client-supplied id.
    if (currentObject === null) {
        return [];
    }

    // Don't enforce this policy if the field history does not exist
    fieldHistory = currentObject.fieldHistory;
    if (!fieldHistory || fieldHistory[property] === null || typeof fieldHistory[property] === "undefined") {
        return [];
    }

    // Get the current field value
    if (typeof currentObject[property] !== "undefined" && currentObject[property] !== null
            && openidm.isEncrypted(currentObject[property])) {
        currentObject[property] = openidm.decrypt(currentObject[property]);
    }

    // Don't enforce this policy if the password hasn't changed
    if (request.action === 'validateProperty' && currentObject[property] === value) {
        return [{"policyRequirement": "IS_NEW"}];
    }

    // Get the last field values
    lastFieldValues = fieldHistory[property];

    if (typeof params.historyLength !== "undefined") {
        historyLength = params.historyLength;
    } else {
        historyLength = lastFieldValues.length;
    }

    numOfFields = lastFieldValues.length;
    // Check if the current value matches any previous values
    for (i = numOfFields - 1; i >= (numOfFields - historyLength) && i >= 0; i--) {
        if ((openidm.isHashed(lastFieldValues[i]) && openidm.matches(value, lastFieldValues[i]))
                || (lastFieldValues[i] === value)) {
            return [{"params": params, "policyRequirement": "IS_NEW"}];
        }
    }

    return [];
}
