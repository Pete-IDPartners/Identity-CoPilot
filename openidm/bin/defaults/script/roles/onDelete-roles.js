/*
 * Copyright 2014-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

/**
 * Prevents roles from being deleted that are currently assigned to users.
 * The expectation is that the 'object' value is the role fully loaded with all member relationship edges.
 */
if (object && object.members && object.members.length > 0) {
    throw {
        "code" : 409,
        "message" : "Cannot delete a role that is currently granted"
    };
}
