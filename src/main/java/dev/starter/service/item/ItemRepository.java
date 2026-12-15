package dev.starter.service.item;

import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
class ItemRepository {

    private final JdbcClient jdbc;

    ItemRepository(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    List<Item> findAll() {
        return jdbc.sql("select id, name, created_at from items order by id")
                .query(Item.class)
                .list();
    }

    Optional<Item> findById(long id) {
        return jdbc.sql("select id, name, created_at from items where id = :id")
                .param("id", id)
                .query(Item.class)
                .optional();
    }

    Item insert(String name) {
        return jdbc.sql("insert into items (name) values (:name) returning id, name, created_at")
                .param("name", name)
                .query(Item.class)
                .single();
    }
}
