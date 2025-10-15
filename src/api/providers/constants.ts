import { X_DEEPFLOW_VERSION } from "../../shared/deepflow/headers"
import { Package } from "../../shared/package"

export const DEFAULT_HEADERS = {
	"HTTP-Referer": "https://deepflow.ai",
	"X-Title": "Kilo Code",
	[X_DEEPFLOW_VERSION]: Package.version,
	"User-Agent": `Kilo-Code/${Package.version}`,
}
