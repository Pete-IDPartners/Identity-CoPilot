/*
 * Copyright 2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

/*global input, objectID */

(function () {
    // Create a change patch
    var patch = [{ "operation" : "replace", "field" : "/active", "value" : false },{ "operation" : "replace", "field" : "/accountStatus", "value" : "inactive" }];

    logger.debug("Performing Sunset Task on {} ({})", input.mail, objectID);

    // Perform update via patch so that we can do so regardless of revision change
    // NOTE: If we were to use update and the object had been modified during script execution
    // update would fail due to conflicting revision numbers
    openidm.patch(objectID, null, patch);

    // Update method:
    // input['active'] = false;
    // openidm.update(objectID, input['_rev'], input);

    return true; // return true to indicate successful completion
}());
