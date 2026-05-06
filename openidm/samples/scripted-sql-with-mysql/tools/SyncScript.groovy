/*
 * Copyright 2015-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */
package org.forgerock.openicf.connectors.hrdb

import java.sql.Connection

import groovy.sql.Sql
import org.forgerock.openicf.connectors.groovy.OperationType
import org.forgerock.openicf.connectors.scriptedsql.ScriptedSQLConfiguration
import org.identityconnectors.common.logging.Log
import org.identityconnectors.framework.common.exceptions.ConnectorException
import org.identityconnectors.framework.common.objects.ObjectClass
import org.identityconnectors.framework.common.objects.OperationOptions

/**
 * Built-in accessible objects
 **/

// OperationType is SYNC or GET_LATEST_SYNC_TOKEN for this script
def operation = operation as OperationType

// The configuration class created specifically for this connector
def configuration = configuration as ScriptedSQLConfiguration

// Default logging facility
def log = log as Log

// The objectClass of the object to be created, e.g. ACCOUNT or GROUP
def objectClass = objectClass as ObjectClass

/**
 * Script action - Customizable
 *
 * Retrieve all objects in the external source updated since token
 *
 * This script should use the handler to process the result set
 **/

log.info("Entering {0} Script", operation)

def ORG = new ObjectClass("organization")
def connection = connection as Connection
def sql = new Sql(connection)


switch (operation) {
    case OperationType.SYNC:
        def options = options as OperationOptions
        def token = token as Object

        def tstamp = null
        if (token != null) {
            tstamp = new java.sql.Timestamp(token)
        } else {
            def today = new Date()
            tstamp = new java.sql.Timestamp(today.time)
        }
        switch (objectClass) {
            case ObjectClass.ACCOUNT:
                sql.eachRow("select * from users where timestamp > ${tstamp}", { row ->
                    def cararray = []
                    def userid = row.id as Integer
                    sql.eachRow("SELECT * FROM car WHERE users_id = ${userid}", { car ->
                        if (car.year) {
                            cararray.add([
                                    year : car.year,
                                    make : car.make,
                                    model: car.model
                            ])
                        }
                    })
                    handler({
                        syncToken row.timestamp.getTime()
                        CREATE_OR_UPDATE()
                        object {
                            id row.uid
                            uid row.id as String
                            attribute 'uid', row.uid
                            attribute 'fullname', row.fullname
                            attribute 'firstname', row.firstname
                            attribute 'lastname', row.lastname
                            attribute 'email', row.email
                            attribute 'cars', cararray
                            attribute 'organization', row.organization
                        }
                    })
                })
                break

            case ObjectClass.GROUP:
                sql.eachRow("SELECT * FROM account_groups where timestamp > ${tstamp}", { row ->
                    def groupid = row.id as Integer
                    def userlist = []
                    sql.eachRow("SELECT users_id FROM groups_users WHERE groups_id = ${groupid}", { user ->
                        userlist.add([
                                uid: user.users_id
                        ])
                    })
                    handler({
                        syncToken row.timestamp.getTime()
                        CREATE_OR_UPDATE()
                        object {
                            id row.id as String
                            uid row.name
                            delegate.objectClass(ObjectClass.GROUP)
                            attribute 'gid', row.gid
                            attribute 'description', row.description
                            attribute 'users', userlist
                        }
                    })
                })
                break

            case ORG:
                sql.eachRow("SELECT * FROM organizations where timestamp > ${tstamp}", { row ->
                    handler({
                        syncToken row.timestamp.getTime()
                        CREATE_OR_UPDATE()
                        object {
                            id row.id as String
                            uid row.name
                            delegate.objectClass(ORG)
                            attribute 'description', row.description
                        }
                    })
                })
                break

            default:
                log.error("Sync script: objectClass {0} is not handled by the Sync script", objectClass)
                throw new UnsupportedOperationException(operation.name() + " operation of type:" +
                        objectClass.objectClassValue + " is not supported.")
        }

        break
    case OperationType.GET_LATEST_SYNC_TOKEN:

        switch (objectClass) {
            case ObjectClass.ACCOUNT:
                row = sql.firstRow("select max(timestamp) as timestamp from users")
                break

            case ObjectClass.GROUP:
                row = sql.firstRow("select max(timestamp) as timestamp from account_groups")
                break
            case ORG:
                row = sql.firstRow("select max(timestamp) as timestamp from organizations")
                break

            default:
                throw new UnsupportedOperationException(operation.name() + " operation of type:" +
                        objectClass.objectClassValue + " is not supported.")
        }

        log.ok("Get Latest Sync Token script: last token is: {0}", row["timestamp"])
        // We don't want to return the java.sql.Timestamp, it is not a supported data type
        // Get the 'long' version
        return row["timestamp"].getTime()

        break
    default:
        throw new ConnectorException("SyncScript can not handle operation:" + operation.name())
}

