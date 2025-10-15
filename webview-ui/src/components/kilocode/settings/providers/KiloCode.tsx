import { useCallback } from "react"
import { VSCodeTextField } from "@vscode/webview-ui-toolkit/react"
import { getDeepFlowBackendSignInUrl } from "../../helpers"
import { Button } from "@src/components/ui"
import { type ProviderSettings, type OrganizationAllowList } from "@roo-code/types"
import type { RouterModels } from "@roo/api"
import { useAppTranslation } from "@src/i18n/TranslationContext"
import { VSCodeButtonLink } from "@src/components/common/VSCodeButtonLink"
import { inputEventTransform } from "../../../settings/transforms"
import { ModelPicker } from "../../../settings/ModelPicker"
import { vscode } from "@src/utils/vscode"
import { OrganizationSelector } from "../../common/OrganizationSelector"
import { DeepFlowWrapperProperties } from "../../../../../../src/shared/deepflow/wrapper"
import { useKiloIdentity } from "@src/utils/deepflow/useKiloIdentity"

type DeepFlowProps = {
	apiConfiguration: ProviderSettings
	setApiConfigurationField: (field: keyof ProviderSettings, value: ProviderSettings[keyof ProviderSettings]) => void
	currentApiConfigName?: string
	hideDeepFlowButton?: boolean
	routerModels?: RouterModels
	organizationAllowList: OrganizationAllowList
	uriScheme: string | undefined
	kiloCodeWrapperProperties: DeepFlowWrapperProperties | undefined
	uiKind: string | undefined
	deepflowDefaultModel: string
}

export const DeepFlow = ({
	apiConfiguration,
	setApiConfigurationField,
	currentApiConfigName,
	hideDeepFlowButton,
	routerModels,
	organizationAllowList,
	uriScheme,
	uiKind,
	kiloCodeWrapperProperties,
	deepflowDefaultModel,
}: DeepFlowProps) => {
	const { t } = useAppTranslation()
	
	const handleInputChange = useCallback(
		<K extends keyof ProviderSettings, E>(
			field: K,
			transform: (event: E) => ProviderSettings[K] = inputEventTransform,
		) =>
			(event: E | Event) => {
				setApiConfigurationField(field, transform(event as E))
			},
		[setApiConfigurationField],
	)

	// Use the existing hook to get user identity
	const userIdentity = useKiloIdentity(apiConfiguration.deepflowToken || "", "")
	const isDeepFlowAiUser = userIdentity.endsWith("@deepflow.ai")

	const areDeepflowWarningsDisabled = apiConfiguration.deepflowTesterWarningsDisabledUntil
		? apiConfiguration.deepflowTesterWarningsDisabledUntil > Date.now()
		: false

	const handleToggleTesterWarnings = useCallback(() => {
		const newTimestamp = Date.now() + (areDeepflowWarningsDisabled ? 0 : 24 * 60 * 60 * 1000)
		setApiConfigurationField("deepflowTesterWarningsDisabledUntil", newTimestamp)
	}, [areDeepflowWarningsDisabled, setApiConfigurationField])

	return (
		<>
			<div>
				<label className="block font-medium -mb-2">{t("deepflow:settings.provider.account")}</label>
			</div>
			{!hideDeepFlowButton &&
				(apiConfiguration.deepflowToken ? (
					<div>
						<Button
							variant="secondary"
							onClick={async () => {
								setApiConfigurationField("deepflowToken", "")

								vscode.postMessage({
									type: "upsertApiConfiguration",
									text: currentApiConfigName,
									apiConfiguration: {
										...apiConfiguration,
										deepflowToken: "",
										deepflowOrganizationId: undefined,
									},
								})
							}}>
							{t("deepflow:settings.provider.logout")}
						</Button>
					</div>
				) : (
					<VSCodeButtonLink
						variant="secondary"
						href={getDeepFlowBackendSignInUrl(uriScheme, uiKind, kiloCodeWrapperProperties)}>
						{t("deepflow:settings.provider.login")}
					</VSCodeButtonLink>
				))}

			<VSCodeTextField
				value={apiConfiguration?.deepflowToken || ""}
				type="password"
				onInput={handleInputChange("deepflowToken")}
				placeholder={t("deepflow:settings.provider.apiKey")}
				className="w-full">
				<div className="flex justify-between items-center mb-1">
					<label className="block font-medium">{t("deepflow:settings.provider.apiKey")}</label>
				</div>
			</VSCodeTextField>

			<OrganizationSelector showLabel />

			<ModelPicker
				apiConfiguration={apiConfiguration}
				setApiConfigurationField={setApiConfigurationField}
				defaultModelId={deepflowDefaultModel}
				models={routerModels?.["deepflow-openrouter"] ?? {}}
				modelIdKey="deepflowModel"
				serviceName="Kilo Code"
				serviceUrl="https://deepflow.ai"
				organizationAllowList={organizationAllowList}
			/>

			{/* DEEPFLOW-TESTER warnings setting - only visible for @deepflow.ai users */}
			{isDeepFlowAiUser && (
				<div className="mb-4">
					<label className="block font-medium mb-2">Disable DEEPFLOW-TESTER warnings</label>
					<div className="text-sm text-vscode-descriptionForeground mb-2">
						{areDeepflowWarningsDisabled
							? `Warnings disabled until ${new Date(apiConfiguration.deepflowTesterWarningsDisabledUntil || 0).toLocaleString()}`
							: "DEEPFLOW-TESTER warnings are currently enabled"}
					</div>
					<Button variant="secondary" onClick={handleToggleTesterWarnings} className="text-sm">
						{areDeepflowWarningsDisabled ? "Enable warnings now" : "Disable warnings for 1 day"}
					</Button>
				</div>
			)}
		</>
	)
}
