<script lang="ts">
    import { onMount } from "svelte";
    import { page } from "$app/state";
    import { goto } from "$app/navigation";
    import { defaultNavPage } from "$lib/subnav";
    import { base } from "$app/paths";

    onMount(() => {
        if (page.error?.message === "Not Found") {
            if (page.url.pathname.startsWith("/settings")) {
                goto(defaultNavPage("settings"), { replaceState: true });
            } else {
                goto(`${base}/`, { replaceState: true });
            }
        }
    });
</script>
