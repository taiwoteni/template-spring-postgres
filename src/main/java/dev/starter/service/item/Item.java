package dev.starter.service.item;

import java.time.OffsetDateTime;

/** Sample resource. Replace the item package with the project's own domain. */
public record Item(long id, String name, OffsetDateTime createdAt) {}
