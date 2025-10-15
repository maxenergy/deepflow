import { ApiHandlerOptions, ModelRecord } from "../../shared/api"
import { CompletionUsage, OpenRouterHandler } from "./openrouter"
import { getModelParams } from "../transform/model-params"
import { getModels } from "./fetchers/modelCache"
import { DEEP_SEEK_DEFAULT_TEMPERATURE, openRouterDefaultModelId, openRouterDefaultModelInfo } from "@roo-code/types"
import { getKiloBaseUriFromToken } from "../../shared/deepflow/token"
import { ApiHandlerCreateMessageMetadata } from ".."
import { getModelEndpoints } from "./fetchers/modelEndpointCache"
import { getDeepflowDefaultModel } from "./deepflow/getDeepflowDefaultModel"
import { X_DEEPFLOW_ORGANIZATIONID, X_DEEPFLOW_TASKID, X_DEEPFLOW_TESTER } from "../../shared/deepflow/headers"

/**
 * A custom OpenRouter handler that overrides the getModel function
 * to provide custom model information and fetches models from the DeepFlow OpenRouter endpoint.
 */
export class DeepflowOpenrouterHandler extends OpenRouterHandler {
	protected override models: ModelRecord = {}
	defaultModel: string = openRouterDefaultModelId

	protected override get providerName() {
		return "DeepFlow" as const
	}

	constructor(options: ApiHandlerOptions) {
		const baseUri = getKiloBaseUriFromToken(options.deepflowToken ?? "")
		options = {
			...options,
			openRouterBaseUrl: `${baseUri}/api/openrouter/`,
			openRouterApiKey: options.deepflowToken,
		}

		super(options)
	}

	override customRequestOptions(metadata?: ApiHandlerCreateMessageMetadata) {
		const headers: Record<string, string> = {}

		if (metadata?.taskId) {
			headers[X_DEEPFLOW_TASKID] = metadata.taskId
		}

		const deepflowOptions = this.options

		if (deepflowOptions.deepflowOrganizationId) {
			headers[X_DEEPFLOW_ORGANIZATIONID] = deepflowOptions.deepflowOrganizationId
		}

		// Add X-DEEPFLOW-TESTER: SUPPRESS header if the setting is enabled
		if (
			deepflowOptions.deepflowTesterWarningsDisabledUntil &&
			deepflowOptions.deepflowTesterWarningsDisabledUntil > Date.now()
		) {
			headers[X_DEEPFLOW_TESTER] = "SUPPRESS"
		}

		return Object.keys(headers).length > 0 ? { headers } : undefined
	}

	override getTotalCost(lastUsage: CompletionUsage): number {
		const model = this.getModel().info
		if (!model.inputPrice && !model.outputPrice) {
			return 0
		}
		// https://github.com/Kilo-Org/deepflow-backend/blob/eb3d382df1e933a089eea95b9c4387db0c676e35/src/lib/processUsage.ts#L281
		if (lastUsage.is_byok) {
			return lastUsage.cost_details?.upstream_inference_cost || 0
		}
		return lastUsage.cost || 0
	}

	override getModel() {
		let id = this.options.deepflowModel ?? this.defaultModel
		let info = this.models[id] ?? openRouterDefaultModelInfo

		// If a specific provider is requested, use the endpoint for that provider.
		if (this.options.openRouterSpecificProvider && this.endpoints[this.options.openRouterSpecificProvider]) {
			info = this.endpoints[this.options.openRouterSpecificProvider]
		}

		const isDeepSeekR1 = id.startsWith("deepseek/deepseek-r1") || id === "perplexity/sonar-reasoning"

		const params = getModelParams({
			format: "openrouter",
			modelId: id,
			model: info,
			settings: this.options,
			defaultTemperature: isDeepSeekR1 ? DEEP_SEEK_DEFAULT_TEMPERATURE : 0,
		})

		return { id, info, topP: isDeepSeekR1 ? 0.95 : undefined, ...params }
	}

	public override async fetchModel() {
		if (!this.options.deepflowToken || !this.options.openRouterBaseUrl) {
			throw new Error("DeepFlow token + baseUrl is required to fetch models")
		}

		const [models, endpoints, defaultModel] = await Promise.all([
			getModels({
				provider: "deepflow-openrouter",
				deepflowToken: this.options.deepflowToken,
				deepflowOrganizationId: this.options.deepflowOrganizationId,
			}),
			getModelEndpoints({
				router: "openrouter",
				modelId: this.options.deepflowModel,
				endpoint: this.options.openRouterSpecificProvider,
			}),
			getDeepflowDefaultModel(this.options.deepflowToken, this.options.deepflowOrganizationId, this.options),
		])

		this.models = models
		this.endpoints = endpoints
		this.defaultModel = defaultModel
		return this.getModel()
	}
}
