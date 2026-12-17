package tg.lacs.mivaplenu.reference;

import java.util.List;
import java.util.UUID;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/reference")
public class ReferenceController {

    private final CommuneRepository communes;

    public ReferenceController(CommuneRepository communes) {
        this.communes = communes;
    }

    @GetMapping("/communes")
    public List<CommuneResponse> communes() {
        return communes.findByActiveTrueOrderByNameAsc().stream()
                .map(commune -> new CommuneResponse(commune.getId(), commune.getName(), commune.getZone()))
                .toList();
    }

    public record CommuneResponse(UUID id, String name, String zone) {
    }
}
