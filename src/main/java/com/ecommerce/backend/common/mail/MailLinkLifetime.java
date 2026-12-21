package com.ecommerce.backend.common.mail;

/** Shared by token issuance and the validity notices in transactional emails. */
public final class MailLinkLifetime {
    public static final long VERIFICATION_HOURS = 24;
    public static final long PASSWORD_RESET_HOURS = 1;
    public static final long GUEST_ORDER_MINUTES = 30;

    private MailLinkLifetime() {}
}
