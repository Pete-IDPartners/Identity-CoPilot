/*
 * Copyright 2015-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

/**
 * Sets any additional password fields to the value of the main "password" fields if they have not already been set.
 * Additional password fields are declared using the "additionalPasswordFields" global array in the script config.
 */

/*global object */
var additionalPasswordFields,
    object = request.content;

// Set additional password fields using the value of the main password
// Don't set the field if it is already defined
if (additionalPasswordFields !== undefined && object.password !== undefined) {
    for (var key in additionalPasswordFields) {
        var field = additionalPasswordFields[key];
        // Check if the field is not already defined
        if (!object.hasOwnProperty(field)) {
            // Inherit the value
            object[field] = object.password;
        }
    }
}
