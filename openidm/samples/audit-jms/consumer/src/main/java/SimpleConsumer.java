/*
 * Copyright 2016-2026 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */
package consumer.src.main.java;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Hashtable;
import java.util.Properties;

import javax.naming.InitialContext;

import jakarta.jms.ConnectionFactory;
import jakarta.jms.JMSConsumer;
import jakarta.jms.JMSContext;
import jakarta.jms.JMSException;
import jakarta.jms.TextMessage;
import jakarta.jms.Topic;

/**
 * A Simple JMS Topic Consumer.
 */
public final class SimpleConsumer {
    private SimpleConsumer() {
        // hidden constructor
    }

    /**
     * Main method of SimpleConsumer.
     *
     * @param args commandline arguments
     * @throws Exception on failure to consume topic
     */
    public static void main(String[] args) throws Exception {
        if (args.length != 2) {
            System.out.println("Missing connection argument(s). For example: SimpleConsumer "
                    + "org.apache.activemq.artemis.jndi.ActiveMQInitialContextFactory tcp://localhost:61616");
            System.exit(1);
        }

        Hashtable<String, String> contextMap = new Hashtable<>();
        contextMap.put("java.naming.factory.initial", args[0]);
        contextMap.put("java.naming.provider.url", args[1]);
        contextMap.put("topic.forgerock.idm.audit", "forgerock.idm.audit");
        InitialContext context = new InitialContext(contextMap);

        Properties jmsConfig = new Properties();
        jmsConfig.put("connectionFactory", "ConnectionFactory");
        jmsConfig.put("topic", "forgerock.idm.audit");

        ConnectionFactory connectionFactory;
        try {
            connectionFactory = (ConnectionFactory) context.lookup(jmsConfig.getProperty("connectionFactory"));
            System.out.println("Connection factory=" + connectionFactory.getClass().getName());

            try (JMSContext jmsContext = connectionFactory.createContext()) {

                // lookup topic
                String topicName = jmsConfig.getProperty("topic");
                Topic jmsTopic = jmsContext.createTopic(topicName);

                // create a new subscriber to receive messages
                final JMSConsumer consumer = jmsContext.createConsumer(jmsTopic);
                consumer.setMessageListener(message -> {
                    try {
                        if (message instanceof TextMessage) {
                            System.out.println("--------Message "
                                    + new SimpleDateFormat("E yyyy.MM.dd 'at' HH:mm:ss.SSS z").format(new Date())
                                    + "--------");
                            System.out.println(((TextMessage) message).getText());
                            System.out.println("----------------------------------------------------------");
                        } else {
                            System.out.println("--------Received a non-TextMessage--------");
                        }
                    } catch (JMSException e) {
                        throw new IllegalStateException(e);
                    }
                });
                jmsContext.start();
                System.out.println("READY, listening for messages. (Press 'Enter' to exit)");
                System.in.read();
            }
        } catch (Exception e) {
            System.out.println("Caught: " + e);
            e.printStackTrace();
        }
    }
}
