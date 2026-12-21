package com.ecommerce.backend.common.service;

import com.ecommerce.backend.common.mail.MailTemplates;
import com.ecommerce.backend.common.mail.MailTemplates.GuestOrder;
import jakarta.mail.Multipart;
import jakarta.mail.Part;
import jakarta.mail.Session;
import jakarta.mail.internet.MimeMessage;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessagePreparator;
import org.springframework.test.util.ReflectionTestUtils;
import tools.jackson.databind.json.JsonMapper;

import java.math.BigDecimal;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Properties;
import java.util.concurrent.Flow;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.*;

class MailServiceTest {
    private final JavaMailSender smtp = mock(JavaMailSender.class);
    private final MailTemplates templates = new MailTemplates("https://store.example");
    private final JsonMapper json = JsonMapper.builder().build();
    private final MailService service = new MailService(smtp, templates, json);
    private final GuestOrder order = new GuestOrder(42L, "Đã giao", "Đã thanh toán", BigDecimal.TEN, false);

    @BeforeEach
    void configureSender() {
        ReflectionTestUtils.setField(service, "fromAddress", "mail@store.example");
        ReflectionTestUtils.setField(service, "mailUsername", "sender");
    }

    @Test
    void smtpContainsPlainAndHtmlAlternativesInTheSameMessage() throws Exception {
        service.sendVerificationEmail("member@example.com", "verify-id");
        var capture = ArgumentCaptor.forClass(MimeMessagePreparator.class);
        verify(smtp).send(capture.capture());
        var message = new MimeMessage(Session.getInstance(new Properties()));
        capture.getValue().prepare(message);
        message.saveChanges();
        assertThat(message.getSubject()).isEqualTo(templates.verification("verify-id").subject());
        assertThat(message.getAllRecipients()[0].toString()).isEqualTo("member@example.com");
        Part part = message;
        while (!part.isMimeType("multipart/alternative")) {
            part = ((Multipart) part.getContent()).getBodyPart(0);
        }
        var alternatives = (Multipart) part.getContent();
        assertThat(alternatives.getCount()).isEqualTo(2);
        assertThat(alternatives.getBodyPart(0).isMimeType("text/plain")).isTrue();
        assertThat(alternatives.getBodyPart(1).isMimeType("text/html")).isTrue();
        assertThat(alternatives.getBodyPart(0).getContent()).isEqualTo(templates.verification("verify-id").text());
        assertThat(alternatives.getBodyPart(1).getContent()).isEqualTo(templates.verification("verify-id").html());
    }

    @Test
    void brevoReceivesHtmlAndProviderFailurePropagatesToTheOutbox() throws Exception {
        var client = mock(HttpClient.class);
        ReflectionTestUtils.setField(service, "httpClient", client);
        ReflectionTestUtils.setField(service, "brevoApiKey", "test-key");
        HttpResponse<Void> response = mock();
        when(response.statusCode()).thenReturn(201, 503);
        when(client.<Void>send(any(), any())).thenReturn(response);

        service.sendPasswordResetEmail("member@example.com", "reset-id");
        var capture = ArgumentCaptor.forClass(HttpRequest.class);
        verify(client).send(capture.capture(), any());
        var payload = json.readTree(readBody(capture.getValue()));
        assertThat(payload.at("/sender/name").asString()).isEqualTo("TEC");
        assertThat(payload.at("/to/0/email").asString()).isEqualTo("member@example.com");
        assertThat(payload.get("htmlContent").asString()).isEqualTo(templates.passwordReset("reset-id").html());
        assertThat(payload.has("textContent")).isFalse();

        assertThrows(IllegalStateException.class,
                () -> service.sendGuestOrderEmail("guest@example.com", "guest-id", order));
        verifyNoInteractions(smtp);
    }

    @Test
    void missingConfigurationDoesNotMarkGuestMailAsSent() {
        ReflectionTestUtils.setField(service, "mailUsername", "");
        service.sendOrderCancellationEmail("member@example.com", 42L, "Hết hàng");
        assertThrows(IllegalStateException.class,
                () -> service.sendGuestOrderEmail("guest@example.com", "guest-id", order));
        verifyNoInteractions(smtp);
    }

    private static String readBody(HttpRequest request) {
        var body = HttpResponse.BodySubscribers.ofString(StandardCharsets.UTF_8);
        request.bodyPublisher().orElseThrow().subscribe(new Flow.Subscriber<>() {
            public void onSubscribe(Flow.Subscription subscription) { body.onSubscribe(subscription); }
            public void onNext(ByteBuffer buffer) { body.onNext(List.of(buffer)); }
            public void onError(Throwable error) { body.onError(error); }
            public void onComplete() { body.onComplete(); }
        });
        return body.getBody().toCompletableFuture().join();
    }
}
