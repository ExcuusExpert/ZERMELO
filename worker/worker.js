// Cloudflare Worker: haalt je Zermelo-iCal op en geeft compacte JSON terug.
// Secrets: ICAL_URL (je Zermelo-link) en SLEUTEL (zelf verzonnen lang wachtwoord)
export default {
  async fetch(request, env) {
    const sleutel = new URL(request.url).searchParams.get("key");
    if (!env.SLEUTEL || sleutel !== env.SLEUTEL) {
      return new Response("Niet toegestaan", { status: 401 });
    }
    const res = await fetch(env.ICAL_URL);
    if (!res.ok) return Response.json({ fout: res.status }, { status: 502 });

    const nu = Math.floor(Date.now() / 1000);
    const lessen = parseIcal(await res.text())
      .filter((les) => les.e > nu)
      .sort((a, b) => a.s - b.s)
      .slice(0, 8);
    return Response.json({ l: lessen });
  },
};

export function parseIcal(tekst) {
  const regels = tekst.replace(/\r?\n[ \t]/g, "").split(/\r?\n/);
  const lessen = [];
  let ev = null;
  for (const regel of regels) {
    if (regel === "BEGIN:VEVENT") ev = {};
    else if (regel === "END:VEVENT") {
      if (ev && ev.s && ev.e && !ev.weg) {
        lessen.push({ s: ev.s, e: ev.e, v: ev.v || "Les", r: ev.r || "?" });
      }
      ev = null;
    } else if (ev) {
      const i = regel.indexOf(":");
      if (i < 0) continue;
      const naam = regel.slice(0, i).split(";")[0];
      const waarde = regel.slice(i + 1);
      if (naam === "DTSTART") ev.s = naarEpoch(waarde);
      if (naam === "DTEND") ev.e = naarEpoch(waarde);
      if (naam === "SUMMARY") ev.v = schoon(waarde);
      if (naam === "LOCATION") ev.r = schoon(waarde);
      if (naam === "STATUS" && waarde === "CANCELLED") ev.weg = true;
    }
  }
  return lessen;
}

function schoon(t) {
  return t.replace(/\\n/gi, " ").replace(/\\([,;\\])/g, "$1").trim().slice(0, 40);
}

// "20261214T083000Z" (UTC) of "20261214T083000" (Nederlandse tijd)
function naarEpoch(w) {
  const m = w.match(/^(\d{4})(\d\d)(\d\d)T(\d\d)(\d\d)(\d\d)(Z?)$/);
  if (!m) return null;
  const utc = Date.UTC(+m[1], m[2] - 1, +m[3], +m[4], +m[5], +m[6]);
  if (m[7]) return utc / 1000;
  const delen = new Intl.DateTimeFormat("en-US", {
    timeZone: "Europe/Amsterdam", hourCycle: "h23",
    year: "numeric", month: "numeric", day: "numeric",
    hour: "numeric", minute: "numeric", second: "numeric",
  }).formatToParts(new Date(utc));
  const p = Object.fromEntries(delen.map((d) => [d.type, +d.value]));
  const lokaal = Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute, p.second);
  return (utc - (lokaal - utc)) / 1000;
}
