package com.ecommerce.backend.common.mail;

import com.ecommerce.backend.common.mail.MailTemplates.Content;
import com.ecommerce.backend.common.mail.MailTemplates.GuestOrder;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertThrows;

class MailTemplatesTest {
    private final MailTemplates templates = new MailTemplates("https://store.example///");

    private static void assertLink(Content mail, String path, String lifetime) {
        String url = "https://store.example" + path;
        assertThat(mail.html()).contains("lang=\"vi\"", "href=\"" + url + "\"",
                        "https://store.example/branding/", lifetime)
                .containsOnlyOnce(url)
                .doesNotContain("Nếu nút không hoạt động", " th:", "${", "store.example//");
        assertThat(mail.text()).contains(url, lifetime).doesNotContain("<a ");
    }

    @Test
    void verificationAndPasswordResetUseSeparateRoutesAndLifetimes() {
        var verify = templates.verification("a&b+c=");
        assertLink(verify, "/verify-email?token=a%26b%2Bc%3D", "24 giờ");
        assertThat(verify.subject()).contains("Xác thực email").doesNotContain("token");
        assertThat(verify.html()).doesNotContain("Thông tin đơn hàng", "Yêu cầu liên kết mới");

        var reset = templates.passwordReset("reset-token");
        assertLink(reset, "/reset-password?token=reset-token", "1 giờ");
        assertThat(reset.html()).contains("Mật khẩu hiện tại").doesNotContain("24 giờ");
    }

    @Test
    void guestOrdersPreserveTheFragmentAndOfferANewLink() {
        for (boolean lookup : new boolean[]{true, false}) {
            GuestOrder order = new GuestOrder(42L, "Đang giao", "Đã thanh toán", new BigDecimal("12490000.00"), lookup);
            var mail = templates.guestOrder("A-b_C", order);
            assertLink(mail, "/track-order#token=A-b_C", "30 phút");
            assertThat(mail.html()).contains(lookup ? "Tra cứu đơn hàng" : "Cập nhật đơn hàng");
            for (String body : new String[]{mail.text(), mail.html()}) {
                assertThat(body).contains("#42", "Đang giao", "Đã thanh toán", "12.490.000 ₫",
                        "https://store.example/track-order?orderId=42").doesNotContain("/track-order?token=");
            }
        }
    }

    @Test
    void cancellationEscapesNotesAndNeverDisplaysInternalReasonsOrExpiry() {
        String reason = "Hết hàng & <b>tạm ngưng</b>";
        var mail = templates.cancellation(42L, reason);
        assertLink(mail, "/account/orders/42", "3–5 ngày làm việc");
        assertThat(mail.html()).contains("Hết hàng &amp; &lt;b&gt;").doesNotContain("<b>", "Dùng một lần");
        assertThat(mail.text()).contains(reason);
        assertThat(templates.cancellation(42L, "Cancelled by Admin via status update").html())
                .doesNotContain("Cancelled by Admin", "Lý do hủy");
        assertThat(templates.cancellation(42L, null).text()).doesNotContain("null", "Lý do hủy");
    }

    @Test
    void rejectsNonWebBaseUrls() {
        assertThrows(IllegalArgumentException.class, () -> new MailTemplates("file:///tmp/"));
    }
}
