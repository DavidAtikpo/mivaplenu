package tg.lacs.mivaplenu.feed;

import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface JobPostRepository extends JpaRepository<JobPost, UUID> {

    List<JobPost> findAllByOrderByPublishedAtDesc();
}
