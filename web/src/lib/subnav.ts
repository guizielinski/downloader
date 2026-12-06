import { browser } from "$app/environment";
import { base } from "$app/paths";

const defaultNavPage = (page: "settings") => {
    if (browser && window.innerWidth <= 750) {
        return `${base}/${page}`;
    }

    switch (page) {
        case "settings":
            return `${base}/settings/appearance`;
    }
}

export { defaultNavPage };
