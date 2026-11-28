import Component from "@glimmer/component";

const SCORE_LABELS = [
  ["Writing", "writing"],
  ["Code Creation", "creation", "Creation"],
  ["Management", "management"],
  ["Mitigation", "mitigation"],
];
const DISPLAY_ORDER = [
  ["management", "Management", "clipboard-list"],
  ["mitigation", "Mitigation", "leaf"],
  ["creation", "Code Creation", "keyboard"],
  ["writing", "Writing", "notebook-pen"],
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

  for (const [label, metric, legacyLabel] of SCORE_LABELS) {
    const labelPattern = legacyLabel ? `(?:${label}|${legacyLabel})` : label;
    const matches = [
      ...text.matchAll(new RegExp(`^\\s*${labelPattern}\\s*:\\s*([0-5])\\s*$`, "gim")),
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
        return DISPLAY_ORDER.map(([metric, label, icon]) => {
          const value = scores[metric];

          return {
            className: `topic-ai-metric-badge topic-ai-metric-badge--${metric} topic-ai-metric-badge--${scoreClass(value)}`,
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
      <span class="topic-ai-metric-badges" aria-label="AI metrics">
        {{#each this.badges as |badge|}}
          <span
            class={{badge.className}}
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
              {{#if (eq badge.icon "clipboard-list")}}
                <rect width="8" height="4" x="8" y="2" rx="1" ry="1" />
                <path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2" />
                <path d="M12 11h4" />
                <path d="M12 16h4" />
                <path d="M8 11h.01" />
                <path d="M8 16h.01" />
              {{else if (eq badge.icon "leaf")}}
                <path d="M11 20a10 10 0 0010-10 25.9 25.9 0 00-1.04-7.281 1 1 0 00-1.755-.325C15.833 5.5 13 5.5 9.8 6.1A7 7 0 0011 20" />
                <path d="M2 21a5 5 0 012.911-4.544C7.613 15.212 8.351 15.24 11 13" />
              {{else if (eq badge.icon "keyboard")}}
                <path d="M10 8h.01" />
                <path d="M12 12h.01" />
                <path d="M14 8h.01" />
                <path d="M16 12h.01" />
                <path d="M18 8h.01" />
                <path d="M6 8h.01" />
                <path d="M7 16h10" />
                <path d="M8 12h.01" />
                <rect width="20" height="16" x="2" y="4" rx="2" />
              {{else if (eq badge.icon "notebook-pen")}}
                <path d="M13.4 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-7.4" />
                <path d="M2 6h4" />
                <path d="M2 10h4" />
                <path d="M2 14h4" />
                <path d="M2 18h4" />
                <path d="M21.378 5.626a1 1 0 1 0-3.004-3.004l-5.01 5.012a2 2 0 0 0-.506.854l-.837 2.87a.5.5 0 0 0 .62.62l2.87-.837a2 2 0 0 0 .854-.506z" />
              {{/if}}
            </svg>
            <span class="topic-ai-metric-badge__value">{{badge.value}}</span>
          </span>
        {{/each}}
      </span>
    {{/if}}
  </template>
}
