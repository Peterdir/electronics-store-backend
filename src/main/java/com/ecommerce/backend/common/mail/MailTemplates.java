package com.ecommerce.backend.common.mail;

import lombok.Builder;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.util.UriUtils;
import org.thymeleaf.TemplateEngine;
import org.thymeleaf.context.Context;
import org.thymeleaf.templateresolver.ClassLoaderTemplateResolver;

import java.math.BigDecimal;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.text.NumberFormat;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;

@Component
public class MailTemplates {
    private static final Locale VI = Locale.forLanguageTag("vi-VN");
    private final TemplateEngine engine;
    private final String storefront;

    public MailTemplates(@Value("${app.frontend-url:http://localhost:3000}") String frontendUrl) {
        storefront = frontendUrl.strip().replaceAll("/+$", "");
        URI base = URI.create(storefront);
        if (base.getHost() == null || !("https".equalsIgnoreCase(base.getScheme())
                || "http".equalsIgnoreCase(base.getScheme())) || base.getUserInfo() != null
                || base.getQuery() != null || base.getFragment() != null) {
            throw new IllegalArgumentException("app.frontend-url must be an HTTP(S) base URL");
        }
        var resolver = new ClassLoaderTemplateResolver();
        resolver.setPrefix("templates/mail/");
        resolver.setSuffix(".html");
        resolver.setCharacterEncoding(StandardCharsets.UTF_8.name());
        engine = new TemplateEngine();
        engine.setTemplateResolver(resolver);
    }

    public record Content(String subject, String text, String html) {}
    public record GuestOrder(Long id, String status, String payment, BigDecimal total, boolean lookup) {}

    @Builder
    public record Message(String subject, String title, String artwork, String intro,
                          String action, String url, String validity, String notice,
                          Map<String, String> details, String renewUrl) {}

    public Content verification(String token) {
        return render(Message.builder()
                .subject("Xác thực email để kích hoạt tài khoản TEC")
                .title("Xác thực email")
                .artwork("verify")
                .intro("Cảm ơn bạn đã đăng ký tài khoản TEC. Chọn “Xác thực email” rồi xác nhận trên trang web để kích hoạt tài khoản.")
                .action("Xác thực email")
                .url(storefront + "/verify-email?token=" + UriUtils.encode(token, StandardCharsets.UTF_8))
                .validity(MailLinkLifetime.VERIFICATION_HOURS + " giờ")
                .notice("Nếu bạn không đăng ký tài khoản TEC, hãy bỏ qua email này.")
                .build());
    }

    public Content passwordReset(String token) {
        return render(Message.builder()
                .subject("Đặt lại mật khẩu tài khoản TEC")
                .title("Đặt lại mật khẩu")
                .artwork("reset")
                .intro("TEC đã nhận được yêu cầu đặt lại mật khẩu cho tài khoản của bạn. Nếu bạn đã gửi yêu cầu này, hãy chọn “Tạo mật khẩu mới” để tiếp tục.")
                .action("Tạo mật khẩu mới")
                .url(storefront + "/reset-password?token=" + UriUtils.encode(token, StandardCharsets.UTF_8))
                .validity(MailLinkLifetime.PASSWORD_RESET_HOURS + " giờ")
                .notice("Nếu bạn không yêu cầu đặt lại mật khẩu, hãy bỏ qua email này. Mật khẩu hiện tại của bạn vẫn giữ nguyên.")
                .build());
    }

    public Content cancellation(Long orderId, String reason) {
        var details = new LinkedHashMap<String, String>();
        details.put("Mã đơn hàng", "#" + orderId);
        if (reason != null && !reason.isBlank() && !"Cancelled by Admin via status update".equals(reason)) {
            details.put("Lý do hủy", reason.strip());
        }
        return render(Message.builder()
                .subject("TEC đã hủy đơn hàng #" + orderId)
                .title("Đơn hàng đã hủy")
                .artwork("order")
                .intro("TEC rất tiếc phải hủy đơn hàng của bạn. Chúng tôi xin lỗi vì sự bất tiện này.")
                .details(details)
                .action("Xem chi tiết đơn hàng")
                .url(storefront + "/account/orders/" + orderId)
                .notice("Nếu bạn đã thanh toán, TEC sẽ xử lý hoàn tiền trong vòng 3–5 ngày làm việc.")
                .build());
    }

    public Content guestOrder(String token, GuestOrder order) {
        var amount = NumberFormat.getNumberInstance(VI);
        amount.setMaximumFractionDigits(Math.max(0, order.total().scale()));
        var details = new LinkedHashMap<String, String>();
        details.put("Mã đơn hàng", "#" + order.id());
        details.put("Trạng thái", order.status());
        details.put("Thanh toán", order.payment());
        details.put("Tổng tiền", amount.format(order.total()) + " ₫");
        return render(Message.builder()
                .subject(order.lookup() ? "Tra cứu đơn hàng #" + order.id() + " tại TEC"
                        : "TEC • Đơn hàng #" + order.id() + " — " + order.status())
                .title(order.lookup() ? "Tra cứu đơn hàng" : "Cập nhật đơn hàng")
                .artwork("order")
                .intro(order.lookup()
                        ? "Bạn vừa yêu cầu tra cứu đơn hàng tại TEC. Chọn “Xem đơn hàng” rồi xác nhận để xem chi tiết."
                        : "TEC vừa cập nhật đơn hàng của bạn. Bạn có thể xem trạng thái mới nhất trong phần chi tiết đơn hàng.")
                .details(details)
                .action("Xem đơn hàng")
                .url(storefront + "/track-order#token=" + UriUtils.encode(token, StandardCharsets.UTF_8))
                .validity(MailLinkLifetime.GUEST_ORDER_MINUTES + " phút")
                .renewUrl(storefront + "/track-order?orderId=" + order.id())
                .notice("Liên kết này cho phép truy cập thông tin đơn hàng của bạn. Vui lòng không chuyển tiếp email cho người khác.")
                .build());
    }

    private Content render(Message mail) {
        var context = new Context(VI);
        context.setVariable("storefront", storefront);
        context.setVariable("mail", mail);
        String html = engine.process("transactional", context);

        var text = new StringBuilder("TEC — ").append(mail.title()).append("\n\n")
                .append(mail.intro()).append("\n\n");
        if (mail.details() != null) {
            mail.details().forEach((label, value) -> text.append(label).append(": ").append(value).append('\n'));
            text.append('\n');
        }
        text.append(mail.action()).append(":\n").append(mail.url()).append("\n\n");
        if (mail.validity() != null) {
            text.append("Liên kết dùng một lần, có hiệu lực trong ").append(mail.validity()).append(".\n");
        }
        if (mail.renewUrl() != null) {
            text.append("Nếu liên kết hết hạn, hãy yêu cầu liên kết mới tại ").append(mail.renewUrl()).append('\n');
        }
        text.append('\n').append(mail.notice());
        return new Content(mail.subject(), text.toString(), html);
    }
}
