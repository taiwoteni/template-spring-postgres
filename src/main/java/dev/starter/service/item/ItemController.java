package dev.starter.service.item;

import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.util.UriComponentsBuilder;

@RestController
@RequestMapping("/api/items")
class ItemController {

    private final ItemRepository items;

    ItemController(ItemRepository items) {
        this.items = items;
    }

    @GetMapping
    List<Item> list() {
        return items.findAll();
    }

    @GetMapping("/{id}")
    ResponseEntity<Item> get(@PathVariable long id) {
        return ResponseEntity.of(items.findById(id));
    }

    @PostMapping
    ResponseEntity<Item> create(@Valid @RequestBody CreateItemRequest request, UriComponentsBuilder uri) {
        Item item = items.insert(request.name().strip());
        return ResponseEntity.created(uri.path("/api/items/{id}").build(item.id()))
                .body(item);
    }
}
