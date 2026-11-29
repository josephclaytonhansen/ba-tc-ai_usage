import Component from "@glimmer/component";

const SCORE_LABELS = [
  ["Communication", "communications", ["Writing"]],
  ["Product", "product", ["Code Creation", "Creation"]],
  ["Quality Check", "quality_check", ["Management"]],
  ["Ethical Concerns", "ethical_concerns", ["Mitigation"]],
];
const DISPLAY_ORDER = [
  ["communications", "communication", "Communication", "message-square"],
  ["product", "product", "Product", "terminal"],
  ["quality_check", "quality-check", "Quality Check", "search-check"],
  [
    "ethical_concerns",
    "ethical-concerns",
    "Ethical Concerns",
    "face-slightly-smiling",
  ],
];

function postText(post) {
  if (typeof post.raw === "string") {
    return post.raw;
  }

  if (typeof post.cooked === "string") {
    const body = new DOMParser().parseFromString(post.cooked, "text/html").body;
    body.querySelectorAll("br").forEach((element) => element.replaceWith("\n"));
    body
      .querySelectorAll("p, li, pre, blockquote, h1, h2, h3, h4, h5, h6")
      .forEach((element) => element.append("\n"));

    return body.textContent ?? "";
  }

  return "";
}

function parseScores(text) {
  const scores = {};

  for (const [label, metric, legacyLabels] of SCORE_LABELS) {
    const labelPattern = [label, ...legacyLabels]
      .map((candidate) => candidate.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"))
      .join("|");
    const matches = [
      ...text.matchAll(
        new RegExp(`^\\s*(?:${labelPattern})\\s*:\\s*([0-5])\\s*$`, "gim")
      ),
    ];

    if (matches.length !== 1) {
      return null;
    }

    scores[metric] = Number(matches[0][1]);
  }

  return scores;
}

function scoreClass(score) {
  if (score === 0) {
    return "score-zero";
  }
  if (score === 1) {
    return "score-one";
  }
  return "score-high";
}

export default class TopicAiMetricBadges extends Component {
  get faqUrl() {
    const url = settings.ai_usage_metrics_faq?.trim();
    return url || null;
  }

  get topic() {
    return this.args.outletArgs?.model ?? this.args.outletArgs?.topic;
  }

  get badges() {
    const categoryId = Number(settings.metrics_category_id);

    if (!categoryId || Number(this.topic?.category_id) !== categoryId) {
      return [];
    }

    const posts = this.topic?.postStream?.posts ?? [];

    for (const post of [...posts].reverse()) {
      const username = post.username ?? post.user?.username;

      if (username?.toLowerCase() !== "system") {
        continue;
      }

      const scores = parseScores(postText(post));

      if (scores) {
        return DISPLAY_ORDER.map(([metric, className, label, icon]) => {
          const value = scores[metric];

          return {
            className: `topic-ai-metric-badge topic-ai-metric-badge--${className} topic-ai-metric-badge--${scoreClass(value)}`,
            icon,
            label,
            value,
          };
        });
      }
    }

    return [];
  }

  <template>
    {{#if this.badges.length}}
      <span class="topic-ai-metric-badge-group" role="group" aria-label="AI usage metrics">
        <span class="topic-ai-metric-badge-label">AI Usage:</span>
        <span class="topic-ai-metric-badges">
          {{#each this.badges as |badge|}}
            <a
              class={{badge.className}}
              href={{this.faqUrl}}
              title="{{badge.label}}: {{badge.value}}"
              aria-label="{{badge.label}}: {{badge.value}}"
            >
              <svg
                class="topic-ai-metric-badge__icon"
                xmlns="http://www.w3.org/2000/svg"
                width="24"
                height="24"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
                focusable="false"
              >
                {{#if (eq badge.icon "message-square")}}
                  <path d="M22 17a2 2 0 0 1-2 2H6.828a2 2 0 0 0-1.414.586l-2.202 2.202A.71.71 0 0 1 2 21.286V5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2z" />
                {{else if (eq badge.icon "terminal")}}
                  <path d="M12 19h8" />
                  <path d="m4 17 6-6-6-6" />
                {{else if (eq badge.icon "search-check")}}
                  <path d="m8 11 2 2 4-4" />
                  <circle cx="11" cy="11" r="8" />
                  <path d="m21 21-4.3-4.3" />
                {{else if (eq badge.icon "face-slightly-smiling")}}
                  <path d="M15 10V9" />
                  <path d="M16.472 15a6 6 0 0 1-8.943 0" />
                  <path d="M9 10V9" />
                  <circle cx="12" cy="12" r="10" />
                {{/if}}
              </svg>
              <span class="topic-ai-metric-badge__value">{{badge.value}}</span>
            </a>
          {{/each}}
        </span>
      </span>
    {{/if}}
  </template>
}
