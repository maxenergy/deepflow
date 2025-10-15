import { JETBRAIN_PRODUCTS, DeepFlowWrapperProperties } from "../../../../src/shared/deepflow/wrapper"

const getJetbrainsUrlScheme = (code: string) => {
	return JETBRAIN_PRODUCTS[code as keyof typeof JETBRAIN_PRODUCTS]?.urlScheme || "jetbrains"
}

const getDeepFlowSource = (uriScheme: string = "vscode", kiloCodeWrapperProperties?: DeepFlowWrapperProperties) => {
	if (
		!kiloCodeWrapperProperties?.kiloCodeWrapped ||
		!kiloCodeWrapperProperties.kiloCodeWrapper ||
		!kiloCodeWrapperProperties.kiloCodeWrapperCode
	) {
		return uriScheme
	}

	return `${getJetbrainsUrlScheme(kiloCodeWrapperProperties.kiloCodeWrapperCode)}`
}

export function getDeepFlowBackendSignInUrl(
	uriScheme: string = "vscode",
	uiKind: string = "Desktop",
	kiloCodeWrapperProperties?: DeepFlowWrapperProperties,
) {
	const baseUrl = "https://deepflow.ai"
	const source = uiKind === "Web" ? "web" : getDeepFlowSource(uriScheme, kiloCodeWrapperProperties)
	return `${baseUrl}/sign-in-to-editor?source=${source}`
}

export function getDeepFlowBackendSignUpUrl(
	uriScheme: string = "vscode",
	uiKind: string = "Desktop",
	kiloCodeWrapperProperties?: DeepFlowWrapperProperties,
) {
	const baseUrl = "https://deepflow.ai"
	const source = uiKind === "Web" ? "web" : getDeepFlowSource(uriScheme, kiloCodeWrapperProperties)
	return `${baseUrl}/users/sign_up?source=${source}`
}
