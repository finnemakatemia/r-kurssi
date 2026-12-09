-- Videon upotus tunnisteella:
--   {{< kurssivideo paiva1-osa1 >}}
--   {{< kurssivideo paiva1-osa1 otsikko="Päivä 1, Osa 1: Positron ja R-perusteet" kohdat="11:56–1:02:37" alku="716" >}}
-- Osoitteet ovat tiedostossa _videot.yml. Tyhjä arvo näyttää "tulossa"-kortin videon tiedoilla.
--
-- Osion videomerkintä (aikakohta näkyy merkintänä; kun videon tunniste on annettu,
-- merkintä on linkki, joka avaa videon suoraan oikeasta kohdasta):
--   {{< videokohta paiva1-osa3 kohdat="10:10–11:56" aihe="zoomaus" >}}

local function tunniste(arvo)
  return arvo:match("embed/([%w_-]+)")
      or arvo:match("[?&]v=([%w_-]+)")
      or arvo:match("youtu%.be/([%w_-]+)")
      or arvo:match("^([%w_-]+)$")
end

local function escape_html(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local videon_nimi = {
  ["ennakkovideo"] = "Ennakkovideo",
  ["paiva1-osa1"] = "Päivä 1, Osa 1",
  ["paiva1-osa2"] = "Päivä 1, Osa 2",
  ["paiva1-osa3"] = "Päivä 1, Osa 3 (jatkovideo)",
}

-- "1:02:37–1:16:34" -> 3757, "10:10–11:56" -> 610
local function sekunnit(kohdat)
  local h, m, s = kohdat:match("^%s*(%d+):(%d%d):(%d%d)")
  if h then return tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s) end
  m, s = kohdat:match("^%s*(%d+):(%d%d)")
  if m then return tonumber(m) * 60 + tonumber(s) end
  return nil
end

return {
  -- Aikaleimalinkki tekstin sisällä (Videot-sivu): {{< aikaleima paiva1-osa1 "11:56" >}}
  ["aikaleima"] = function(args, kwargs, meta)
    local avain = pandoc.utils.stringify(args[1])
    local kohta = args[2] and pandoc.utils.stringify(args[2]) or ""
    local arvo = ""
    if meta.videot and meta.videot[avain] then
      arvo = pandoc.utils.stringify(meta.videot[avain])
    end
    local id = tunniste(arvo)
    if id then
      local href = "https://www.youtube.com/watch?v=" .. id
      local alku = sekunnit(kohta)
      if alku then href = href .. "&amp;t=" .. alku .. "s" end
      return pandoc.RawInline("html", '<a class="aikaleima" href="' .. href ..
        '" target="_blank" rel="noopener" title="Avaa video tästä kohdasta">▶ ' .. escape_html(kohta) .. "</a>")
    end
    return pandoc.RawInline("html", '<span class="aikaleima">' .. escape_html(kohta) .. "</span>")
  end,

  ["videokohta"] = function(args, kwargs, meta)
    local avain = pandoc.utils.stringify(args[1])
    local kohdat = kwargs["kohdat"] and pandoc.utils.stringify(kwargs["kohdat"]) or ""
    local aihe = kwargs["aihe"] and pandoc.utils.stringify(kwargs["aihe"]) or ""
    local nimi = videon_nimi[avain] or avain

    local teksti = "▶ Video: " .. escape_html(nimi)
    if kohdat ~= "" then teksti = teksti .. " · " .. escape_html(kohdat) end
    if aihe ~= "" then teksti = teksti .. ' <span class="video-aihe">(' .. escape_html(aihe) .. ")</span>" end

    local arvo = ""
    if meta.videot and meta.videot[avain] then
      arvo = pandoc.utils.stringify(meta.videot[avain])
    end
    local id = tunniste(arvo)
    if id then
      local href = "https://www.youtube.com/watch?v=" .. id
      local alku = sekunnit(kohdat)
      if alku then href = href .. "&amp;t=" .. alku .. "s" end
      return pandoc.RawBlock("html",
        '<div class="video-merkinta"><a href="' .. href ..
        '" target="_blank" rel="noopener" title="Avaa video tästä kohdasta">' .. teksti .. "</a></div>")
    end
    return pandoc.RawBlock("html", '<div class="video-merkinta">' .. teksti .. "</div>")
  end,

  ["kurssivideo"] = function(args, kwargs, meta)
    local avain = pandoc.utils.stringify(args[1])
    local otsikko = kwargs["otsikko"] and pandoc.utils.stringify(kwargs["otsikko"]) or ""
    local kohdat = kwargs["kohdat"] and pandoc.utils.stringify(kwargs["kohdat"]) or ""
    local alku = kwargs["alku"] and pandoc.utils.stringify(kwargs["alku"]) or ""

    local arvo = ""
    if meta.videot and meta.videot[avain] then
      arvo = pandoc.utils.stringify(meta.videot[avain])
    end

    local kuvaus = ""
    if otsikko ~= "" then
      kuvaus = "<strong>" .. escape_html(otsikko) .. "</strong>"
      if kohdat ~= "" then
        kuvaus = kuvaus .. ' <span class="video-kohdat">(' .. escape_html(kohdat) .. ")</span>"
      end
    end

    local id = tunniste(arvo)
    if not id then
      local teksti = kuvaus ~= ""
        and (kuvaus .. "<br><span class=\"video-ala\">Luentotallenne upotetaan tähän heti julkaisun jälkeen. Voit opiskella saman sisällön suoraan alla olevasta tekstistä.</span>")
        or "Luentotallenne lisätään tähän, kun se on julkaistu."
      return pandoc.RawBlock("html", '<div class="video-tulossa"><div>' .. teksti .. '</div></div>')
    end

    local src = "https://www.youtube-nocookie.com/embed/" .. id
    if alku ~= "" and alku:match("^%d+$") then
      src = src .. "?start=" .. alku
    end

    local header = kuvaus ~= ""
      and ('<div class="video-otsake">▶ ' .. kuvaus .. '</div>')
      or ""

    return pandoc.RawBlock("html",
      '<div class="kurssivideo-kehys">' .. header ..
      '<div class="kurssivideo"><iframe src="' .. src ..
      '" title="' .. escape_html(otsikko ~= "" and otsikko or "Kurssivideo") ..
      '" loading="lazy" referrerpolicy="strict-origin-when-cross-origin" ' ..
      'allow="accelerometer; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" ' ..
      'allowfullscreen></iframe></div></div>')
  end
}
