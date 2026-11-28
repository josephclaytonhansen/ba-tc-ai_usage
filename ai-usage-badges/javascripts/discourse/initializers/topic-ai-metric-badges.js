import { apiInitializer } from "discourse/lib/api";
import TopicAiMetricBadges from "../components/topic-ai-metric-badges";

export default apiInitializer((api) => {
  api.renderInOutlet("topic-title", TopicAiMetricBadges);
  api.renderInOutlet("header-topic-title-suffix", TopicAiMetricBadges);
});
