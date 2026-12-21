package com.ecommerce.backend.common.service;

import com.ecommerce.backend.common.mail.MailTemplates;
import com.ecommerce.backend.common.mail.MailTemplates.Content;
import com.ecommerce.backend.common.mail.MailTemplates.GuestOrder;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import tools.jackson.databind.ObjectMapper;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.function.Supplier;

@Slf4j
@Service
@RequiredArgsConstructor
public class MailService {
    private static final URI BREVO_API_URI = URI.create("https://api.brevo.com/v3/smtp/email");
    private static final String SENDER_NAME = "TEC";

    private final JavaMailSender mailSender;
    private final MailTemplates templates;
    private final ObjectMapper json;
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    @Value("${spring.mail.username:}")
    private String mailUsername;

    @Value("${app.mail.from:noreply@ecommerce.com}")
    private String fromAddress;

    @Value("${app.mail.brevo-api-key:}")
    private String brevoApiKey;

    public void sendVerificationEmail(String toEmail, String token) {
        sendSafely(toEmail, () -> templates.verification(token), "verification");
    }

    public void sendPasswordResetEmail(String toEmail, String token) {
        sendSafely(toEmail, () -> templates.passwordReset(token), "password-reset");
    }

    public void sendOrderCancellationEmail(String toEmail, Long orderId, String reason) {
        sendSafely(toEmail, () -> templates.cancellation(orderId, reason), "order-cancellation");
    }

    public void sendGuestOrderEmail(String toEmail, String token, GuestOrder order) {
        // The outbox must see failures so it can retry with a fresh link.
        send(toEmail, templates.guestOrder(token, order));
    }

    private void sendSafely(String toEmail, Supplier<Content> content, String context) {
        try {
            send(toEmail, content.get());
        } catch (RuntimeException ex) {
            // Exceptions from providers or templates may contain email addresses or tokens.
            log.warn("Failed to send {} email ({})", context, ex.getClass().getSimpleName());
        }
    }

    private void send(String toEmail, Content content) {
        if (StringUtils.hasText(brevoApiKey)) {
            sendViaBrevo(toEmail, content);
            return;
        }
        if (!StringUtils.hasText(mailUsername)) {
            throw new IllegalStateException("Email delivery is not configured");
        }
        mailSender.send(message -> {
            var helper = new MimeMessageHelper(message, true, StandardCharsets.UTF_8.name());
            helper.setFrom(fromAddress, SENDER_NAME);
            helper.setTo(toEmail);
            helper.setSubject(content.subject());
            helper.setText(content.text(), content.html());
        });
    }

    private void sendViaBrevo(String toEmail, Content content) {
        String body = json.writeValueAsString(Map.of(
                "sender", Map.of("email", fromAddress, "name", SENDER_NAME),
                "to", List.of(Map.of("email", toEmail)),
                "subject", content.subject(),
                "htmlContent", content.html()));

        HttpRequest request = HttpRequest.newBuilder(BREVO_API_URI)
                .timeout(Duration.ofSeconds(10))
                .header("api-key", brevoApiKey.trim())
                .header("Content-Type", "application/json")
                .header("Accept", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(body))
                .build();
        try {
            int status = httpClient.send(request, HttpResponse.BodyHandlers.discarding()).statusCode();
            if (status < 200 || status >= 300) {
                log.warn("Brevo returned HTTP {}", status);
                throw new IllegalStateException("Brevo email delivery failed");
            }
        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("Brevo email delivery interrupted", ex);
        } catch (IOException ex) {
            throw new IllegalStateException("Brevo email delivery failed", ex);
        }
    }
}
