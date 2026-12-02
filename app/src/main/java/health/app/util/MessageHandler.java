package health.app.util;

import org.springframework.amqp.core.Queue;
import org.springframework.amqp.rabbit.connection.CachingConnectionFactory;
import org.springframework.amqp.rabbit.core.RabbitAdmin;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.DisposableBean;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
public class MessageHandler implements DisposableBean {

    private final CachingConnectionFactory connectionFactory;
    private final RabbitTemplate rabbitTemplate;
    private final RabbitAdmin rabbitAdmin;

    public MessageHandler(@Value("${rabbitmq.host}") String host,
                          @Value("${rabbitmq.port}") int port,
                          @Value("${rabbitmq.username}") String username,
                          @Value("${rabbitmq.password}") String password) {
        this.connectionFactory = new CachingConnectionFactory(host, port);
        this.connectionFactory.setUsername(username);
        this.connectionFactory.setPassword(password);
        this.rabbitTemplate = new RabbitTemplate(connectionFactory);
        this.rabbitAdmin = new RabbitAdmin(connectionFactory);
    }

    public void envoyerMessage(String queue, Object message) {
        rabbitAdmin.declareQueue(new Queue(queue, true));
        rabbitTemplate.convertAndSend(queue, message);
    }

    @Override
    public void destroy() {
        connectionFactory.destroy();
    }
}
