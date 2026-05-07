/*
 * Copyright 2014-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

import static groovyx.net.http.ContentType.JSON

import groovy.json.JsonBuilder
import groovyx.net.http.RESTClient
import org.apache.http.client.HttpClient
import org.forgerock.openicf.connectors.groovy.OperationType
import org.forgerock.openicf.connectors.scriptedrest.ScriptedRESTConfiguration
import org.identityconnectors.common.logging.Log
import org.identityconnectors.framework.common.objects.Attribute
import org.identityconnectors.framework.common.objects.AttributesAccessor
import org.identityconnectors.framework.common.objects.ObjectClass
import org.identityconnectors.framework.common.objects.OperationOptions

def operation = operation as OperationType
def createAttributes = new AttributesAccessor(attributes as Set<Attribute>)
def configuration = configuration as ScriptedRESTConfiguration
def httpClient = connection as HttpClient
def connection = customizedConnection as RESTClient
def name = id as String
def log = log as Log
def objectClass = objectClass as ObjectClass
def options = options as OperationOptions

log.info("Entering {0} Script", operation)

switch (objectClass) {
    case ObjectClass.ACCOUNT:
        def builder = new JsonBuilder()
        builder {
            '_id' name
            contactInformation {
                telephoneNumber(createAttributes.hasAttribute("telephoneNumber") ? createAttributes.findString("telephoneNumber") : "")
                emailAddress(createAttributes.hasAttribute("emailAddress") ? createAttributes.findString("emailAddress") : "")
            }
            delegate.name({
                familyName(createAttributes.hasAttribute("familyName") ? createAttributes.findString("familyName") : "")
                givenName(createAttributes.hasAttribute("givenName") ? createAttributes.findString("givenName") : "")
            })
            displayName(createAttributes.hasAttribute("displayName") ? createAttributes.findString("displayName") : "")
        }

        if (createAttributes.hasAttribute("password")) {
            builder.content["password"] = createAttributes.findString("password")
        }

        connection.put(
                path: '/api/users/' + name,
                headers: ['If-None-Match': '*'],
                contentType: JSON,
                requestContentType: JSON,
                body: builder.toString())
        break

    case ObjectClass.GROUP:
        def builder = new JsonBuilder()
        builder {
            '_id' name
            members(createAttributes.hasAttribute("members") ? createAttributes.findList("members") : [])
        }
        connection.put(
                path: '/api/groups/' + name,
                headers: ['If-None-Match': '*'],
                body: builder.toString())

}
return name
