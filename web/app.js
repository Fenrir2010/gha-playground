// Replaces the static "See all releases" link with the latest release.
// If the request fails (offline, rate limited, no releases), the static link stays.
async function showLatestRelease() {
  const response = await fetch("https://api.github.com/repos/Fenrir2010/gha-playground/releases/latest");
  if (!response.ok) return;

  const release = await response.json();
  const link = document.createElement("a");
  link.href = release.html_url;
  link.textContent = release.tag_name;

  const date = new Date(release.published_at).toLocaleDateString(undefined, { dateStyle: "long" });
  document.getElementById("release").replaceChildren(link, `, published ${date}`);
}

showLatestRelease().catch(() => {});
