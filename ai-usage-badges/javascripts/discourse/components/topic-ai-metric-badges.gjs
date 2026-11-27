import Component from "@glimmer/component";

const SCORE_LABELS = ["Writing", "Creation", "Management", "Mitigation"];
const DISPLAY_ORDER = [
  ["management", "Management"],
  ["mitigation", "Mitigation"],
  ["creation", "Creation"],
  ["writing", "Writing"],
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

  for (const label of SCORE_LABELS) {
    const matches = [
      ...text.matchAll(new RegExp(`^\\s*${label}\\s*:\\s*([0-5])\\s*$`, "gim")),
    ];

    if (matches.length !== 1) {
      return null;
    }

    scores[label.toLowerCase()] = Number(matches[0][1]);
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
    return this.args.outletArgs?.model;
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
        return DISPLAY_ORDER.map(([metric, label]) => {
          const value = scores[metric];

          return {
            className: `topic-ai-metric-badge topic-ai-metric-badge--${metric} topic-ai-metric-badge--${scoreClass(value)}`,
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
      <div class="topic-ai-metric-badges" aria-label="AI metrics">
        {{#each this.badges as |badge|}}
          <span
            class={{badge.className}}
            title="{{badge.label}}: {{badge.value}}"
            aria-label="{{badge.label}}: {{badge.value}}"
          >{{badge.value}}</span>
        {{/each}}
      </div>
    {{/if}}
  </template>
}
