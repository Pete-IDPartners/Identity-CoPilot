#!/bin/sh
#
# Copyright 2013-2025 Ping Identity Corporation. All Rights Reserved
#
# This code is to be used exclusively in connection with Ping Identity
# Corporation software or services. Ping Identity Corporation only offers
# such software or services to legal entities who have entered into a
# binding license agreement with Ping Identity Corporation.
#

# resolve links - $0 may be a softlink
PRG="$0"

while [ -h "$PRG" ]; do
  ls=`ls -ld "$PRG"`
  link=`expr "$ls" : '.*-> \(.*\)$'`
  if expr "$link" : '/.*' > /dev/null; then
    PRG="$link"
  else
    PRG=`dirname "$PRG"`/"$link"
  fi
done

echo "Executing $PRG..."

# Get standard environment variables
PRGDIR=`dirname "$PRG"`

OPENIDM_HOME=${OPENIDM_HOME:-`(cd "$PRGDIR"; pwd)`}
echo "Starting shell in $OPENIDM_HOME"

if [ -z "$LOGGING_CONFIG" ]; then
  if [ -n "$PROJECT_HOME" -a -r "$PROJECT_HOME"/conf/logback.xml ]; then
    LOGGING_CONFIG="-Dlogback.configurationFile=$PROJECT_HOME/conf/logback.xml"
  elif [ -r "$OPENIDM_HOME"/conf/logback.xml ]; then
    LOGGING_CONFIG="-Dlogback.configurationFile=$OPENIDM_HOME/conf/logback.xml"
  else
    LOGGING_CONFIG="-Dnop"
  fi
fi

java "$LOGGING_CONFIG" $JAVA_OPTS -classpath "$OPENIDM_HOME/bin/*:$OPENIDM_HOME/bundle/*" \
     -Didm.envconfig.dirs="$OPENIDM_HOME/resolver/" \
     -Dopenidm.system.server.root="$OPENIDM_HOME" \
     org.forgerock.openidm.shell.impl.Main "$@"
