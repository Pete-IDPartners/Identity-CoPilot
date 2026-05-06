/*
 * Copyright 2018-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

/**
 * When a managed/user object is deleted, if that managed/user object contains
 * any notifications data in their _notifications property, they will need to be removed so they do
 * not become orphaned objects in the repo.
 */
(function () {
    exports.removeConnectedNotificationData = function (oldObject, resourceName) {
        if (resourceName.startsWith("managed/user")) {
            // delete notification data related to this user
            try {
                (oldObject._notifications || []).forEach(function (relationship) {
                    openidm.delete("internal/notification/" + relationship._refResourceId, null);
                });
            } catch (e) {
                // no problem, simply unable to find a /notification endpoint
            }
        }
    };
}());
