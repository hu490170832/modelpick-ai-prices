# AI model API prices (JSON)

API list prices of AI models from OpenAI, Anthropic, Google, Alibaba, DeepSeek, Mistral,
Moonshot AI, ByteDance Seed and other providers, as plain JSON files. The files are copied from
[modelpick.dev](https://modelpick.dev/), which checks prices every 6 hours; this repository
pulls them on the same schedule and commits only when a price, a model, a plan or a spec
changed. The git history is therefore a history of API price changes.

| File | Contents | Unit |
|---|---|---|
| [`prices.json`](prices.json) | token-priced models (chat, reasoning, embedding, audio) | USD per 1M tokens |
| [`coding-plans.json`](coding-plans.json) | AI coding subscriptions (Claude Code, Codex, GitHub Copilot) | USD per month |
| [`media-prices.json`](media-prices.json) | image, video, text-to-speech and speech-to-text APIs | per image, second, 1M characters or hour, as stated in `unit` |

Raw URL for scripts: `https://raw.githubusercontent.com/hu490170832/modelpick-ai-prices/main/prices.json`.
For the newest copy (updated within 6 hours), use `https://modelpick.dev/data/prices.json`.

## Fields (`prices.json`)

| Field | Meaning |
|---|---|
| `id` | `provider/model`, stable |
| `apiModelId` | the model name you send to the provider's API |
| `price.input`, `price.output` | USD per 1M tokens; `null` = not published, `0` = free |
| `price.cacheRead`, `price.cacheWrite` | prompt caching prices, same unit |
| `longContext[]` | separate prices for prompts above `threshold` input tokens |
| `batch`, `offPeak` | batch and off-peak prices where the provider publishes them |
| `extraPrices` | reasoning output and audio token prices where billed separately |
| `releaseDate`, `contextLength`, `maxOutputTokens`, `status` | specs |
| `source.kind` | `models.dev`, or `verified` when modelpick checked prices against the official pricing page |
| `source.verifiedParts` | price blocks modelpick checked against the provider's pricing page |
| `source.checkedAt` | when modelpick last fetched the price (absent for prices modelpick enters itself) |
| `source.verifiedAt`, `source.officialPricingUrl` | when and where modelpick verified the price (`verified` only) |
| `contentUpdatedAt` | last day this model's prices or specs changed |
| `url` | the model's page on modelpick, with its price history |

Top level: `contentUpdatedAt` is the last day any price or model changed. `updatedAt` and
`checkedAt` are the time of the check that produced the committed copy; checks that found no
change are not committed, so these can be older than the last check on modelpick.dev.

The `description` field at the top of each file explains its own fields in full.

## Where the numbers come from

Most token prices come from [models.dev](https://models.dev/) (MIT License). modelpick checks the
featured models against each provider's official pricing page and marks those blocks in
`source.verifiedParts`. ByteDance Seed (BytePlus ModelArk) prices, coding plans and media prices
are entered and checked by modelpick. Method: https://modelpick.dev/methodology/

Prices are list prices for each provider's own API. Cloud platforms and resellers can charge
differently.

## How this repository is updated

[`.github/workflows/update.yml`](.github/workflows/update.yml) runs
[`scripts/update.sh`](scripts/update.sh) every 6 hours. The script downloads the three files,
ignores the check timestamps when comparing, and refuses to update a file whose number of entries
drops by more than 20% (a broken publish on the site), so a bad day does not overwrite good data.

## License

Data: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) (see [LICENSE](LICENSE)).
Credit modelpick and link to the page of the item you use (the `url` or `page` field).
Keep the models.dev notice from the `attribution` field.
