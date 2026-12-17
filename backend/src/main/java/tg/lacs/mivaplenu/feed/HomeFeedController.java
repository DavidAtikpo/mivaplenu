package tg.lacs.mivaplenu.feed;

import com.fasterxml.jackson.annotation.JsonInclude;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/home")
public class HomeFeedController {

    private final JobPostRepository posts;
    private final NewsItemRepository news;
    private final CommunityEventRepository events;

    public HomeFeedController(
            JobPostRepository posts,
            NewsItemRepository news,
            CommunityEventRepository events) {
        this.posts = posts;
        this.news = news;
        this.events = events;
    }

    @GetMapping
    public HomeFeedResponse feed() {
        return new HomeFeedResponse(
                posts.findAllByOrderByPublishedAtDesc().stream().map(JobPostResponse::from).toList(),
                news.findAllByOrderByPublishedAtDesc().stream().map(NewsResponse::from).toList(),
                events.findAllByOrderByStartsAtAsc().stream().map(EventResponse::from).toList());
    }

    @JsonInclude(JsonInclude.Include.ALWAYS)
    public record HomeFeedResponse(
            List<JobPostResponse> posts,
            List<NewsResponse> news,
            List<EventResponse> events) {
    }

    public record JobPostResponse(
            UUID id,
            String title,
            PostKind kind,
            String description,
            String place,
            Instant publishedAt) {
        static JobPostResponse from(JobPost post) {
            return new JobPostResponse(
                    post.getId(),
                    post.getTitle(),
                    post.getKind(),
                    post.getDescription(),
                    post.getPlace(),
                    post.getPublishedAt());
        }
    }

    public record NewsResponse(UUID id, String title, String summary, Instant publishedAt) {
        static NewsResponse from(NewsItem item) {
            return new NewsResponse(item.getId(), item.getTitle(), item.getSummary(), item.getPublishedAt());
        }
    }

    public record EventResponse(
            UUID id,
            String title,
            String description,
            String place,
            Instant startsAt) {
        static EventResponse from(CommunityEvent event) {
            return new EventResponse(
                    event.getId(),
                    event.getTitle(),
                    event.getDescription(),
                    event.getPlace(),
                    event.getStartsAt());
        }
    }
}
