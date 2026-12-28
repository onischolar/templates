#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let get(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let en = meta.lang_code == "en"
  let latn = get("serbian_script", d: "cyrl") == "latn"
  let sr(c, l) = if latn { l } else { c }
  let tr(c, l, e) = if en { e } else { sr(c, l) }
  let fs = 12pt
  let lead = 1.8pt
  let pitch = fs + lead
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let private(k) = if named { get(k) } else { "" }
  let blank(v) = if has(v) { v } else { [—] }
  let next() = pagebreak(weak: true)
  let main-kind = tr([Докторска дисертација], [Doktorska disertacija], [Doctoral Dissertation])
  let lang = if en { "en" } else { "sr" }
  set document(title: meta.title, author: if has(candidate) { (candidate,) } else { () })
  set text(font: latin-serif, size: fs, top-edge: fs, bottom-edge: 0pt, lang: lang, region: "RS", fill: black)
  set par(leading: lead, spacing: lead, justify: true)
  set page(paper: "a4", margin: 25mm, numbering: none)
  let title-page(other: false) = {
    let english = if other { not en } else { en }
    let title = if other { get("title_other") } else { meta.title }
    let author = if other and has(private("name_other")) { private("name_other") } else { candidate }
    let faculty = if other { private("faculty_other") } else { private("faculty") }
    set text(font: latin-sans, size: 16pt, top-edge: 16pt, lang: if english { "en" } else { "sr" })
    set par(justify: false, first-line-indent: 0pt, leading: 2.4pt, spacing: 2.4pt)
    align(center, {
      v(8mm)
      if named and has(s("cover-logo")) {
        show figure: set figure(numbering: none, outlined: false)
        show figure.caption: none
        show image: set image(width: 30mm, height: 30mm, fit: "contain")
        show figure: f => {
          let parts = oni-parts(f)
          if parts == none { f } else { parts.body }
        }
        s("cover-logo")
      } else { v(30mm) }
      v(5mm)
      if english { [UNIVERSITY OF KRAGUJEVAC] } else { sr([УНИВЕРЗИТЕТ У КРАГУЈЕВЦУ], [UNIVERZITET U KRAGUJEVCU]) }
      if has(faculty) { linebreak(); upper(faculty) }
      v(0.6fr)
      blank(author)
      v(7mm)
      if has(title) { text(size: 22pt, top-edge: 22pt, weight: "bold", upper(title)) }
      v(7mm)
      if english { [Doctoral Dissertation] } else { sr([докторска дисертација], [doktorska disertacija]) }
      v(1.4fr)
      [#if english { [Kragujevac] } else { sr([Крагујевац], [Kragujevac]) }, #blank(get("year"))]
      v(20mm)
    })
  }
  title-page()
  next()
  title-page(other: true)
  next()
  let front-h(c, list: false) = {
    show heading: set text(size: 14pt, top-edge: 14pt, weight: "bold")
    show heading: set block(above: 0pt, below: pitch, sticky: true)
    show heading: set align(left)
    heading(level: 1, numbering: none, outlined: list, c)
  }
  let row(c, l, e, value) = [#tr(c,l,e) #value]
  if named {
    align(center, strong(tr([Идентификациона страница докторске дисертације], [Identifikaciona stranica doktorske disertacije], [Doctoral dissertation identification page])))
    v(pitch)
    context {
      set par(justify: false, first-line-indent: 0pt)
      let form = (
        table.cell(align: center, strong(tr([Аутор], [Autor], [Author]))),
        row([Име и презиме:], [Ime i prezime:], [Name and surname:], candidate),
        row([Датум и место рођења:], [Datum i mesto rođenja:], [Date and place of birth:], private("birth")),
        row([Садашње запослење:], [Sadašnje zaposlenje:], [Current employment:], private("employment")),
        table.cell(align: center, strong(main-kind)),
        row([Наслов:], [Naslov:], [Title:], meta.title),
        row([Број страница:], [Broj stranica:], [No. of pages:], counter(page).final().first()),
        row([Број слика:], [Broj slika:], [No. of images:], query(figure.where(kind: image)).filter(f => f.outlined).len()),
        row([Број библиографских података:], [Broj bibliografskih podataka:], [No. of bibliographic data:], slots.at("bib_entries", default: ()).len()),
        row([Установа и место где је рад израђен:], [Ustanova i mesto gde je rad izrađen:], [Institution and place of work:], private("research_place")),
        row([Научна област:], [Naučna oblast:], [Scientific area:], get("scientific_area")),
        row([УДК:], [UDK:], [UDK:], get("udk")),
        row([Ментор:], [Mentor:], [Mentor:], private("advisor")),
        if en { row([], [], [Topic Application Date:], private("topic_date")) },
        row([Број и датум одлуке Већа универзитета о прихватању теме докторске дисертације:], [Broj i datum odluke Veća univerziteta o prihvatanju teme doktorske disertacije:], [Decision number and date of acceptance of the doctoral dissertation topic:], private("topic_decision"))
      ).filter(x => x != none)
      align(center, block(width: 90%, table(columns: (1fr,), stroke: .5pt, inset: (x: 3pt, top: 2pt, bottom: 6pt), align: left + top, ..form)))
    }
    next()
  }
  if named and has(s("acknowledgements")) {
    front-h(tr([Захвалница], [Zahvalnica], [Acknowledgements]))
    s("acknowledgements")
    next()
  }
  let abstract-page(english, body, keywords) = if has(body) {
    set text(lang: if english { "en" } else { "sr" })
    front-h(if english { [Abstract] } else { sr([Сажетак], [Sažetak]) })
    body
    if not english and not en and has(s("abstract")) and has(s("abstract-sr")){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([Сажетак на српском већ користи главно поље за сажетак. Обједините оба текста у један сажетак.],[Sažetak na srpskom već koristi glavno polje za sažetak. Objedinite oba teksta u jedan sažetak.],[The Serbian abstract already uses the primary Abstract field. Combine both texts into one abstract.])))}
    if keywords.len() > 0 {
      v(pitch)
      [#strong(if english { [Key words:] } else { sr([Кључне речи:], [Ključne reči:]) }) #keywords.join(", ")]
    }
    next()
  }
  abstract-page(en, if not en and not has(s("abstract")) {s("abstract-sr")}else{s("abstract")}, meta.keywords_list)
  abstract-page(not en, if en { s("abstract-sr") } else { s("abstract-en") }, if en { get("keywords_sr").split(",").filter(x => x != "") } else { meta.keywords_en_list })
  front-h(tr([Садржај], [Sadržaj], [Contents]))
  {
    set par(justify: false, leading: lead, spacing: lead)
    show outline.entry: set block(above: 0pt, below: lead)
    outline(title: none, depth: 3, indent: 1.2em)
  }
  next()
  set page(numbering: "1", number-align: bottom + center)
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering: "1.1", supplement: if not en and latn { [Poglavlje] } else { auto })
  show heading: set text(weight: "bold")
  show heading: set block(above: pitch, below: pitch, sticky: true)
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading.where(level: 1): set text(size: 16pt, top-edge: 16pt)
  show heading.where(level: 2): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 3): set text(size: 12pt)
  show figure.where(kind: image): set figure(supplement: tr([Слика], [Slika], [Figure]))
  show figure.where(kind: table): set figure(supplement: tr([Табела], [Tabela], [Table]))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(justify: false, leading: lead, spacing: lead)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(center, c))
  show figure: set block(above: pitch, below: pitch)
  set table(align: left + top)
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: lead, spacing: lead)
  set math.equation(numbering: "(1)", supplement: tr([Једначина], [Jednačina], [Equation]))
  let parts(body) = {
    let sections = ()
    let buffer = ()
    let empty(x) = x in ([], [ ]) or x.func() == parbreak
    for x in body.at("children", default: (body,)) {
      if x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1 {
        let last = buffer.enumerate().filter(p => not empty(p.last())).last(default: none)
        let markers = if last != none and last.last().func() == (context []).func() { buffer.slice(last.first()) } else { () }
        if markers.len() > 0 { buffer = buffer.slice(0, last.first()) }
        if buffer.any(x => not empty(x)) { sections.push(buffer.join()) }
        buffer = markers
        buffer.push(x)
      } else { buffer.push(x) }
    }
    if buffer.len() > 0 { sections.push(buffer.join()) }
    sections
  }
  if has(s("body")) {
    set par(first-line-indent:(amount:18pt,all:true))
    show figure.caption:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    for (i, part) in parts(s("body")).enumerate() {
      if i > 0 { next() }
      part
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    next()
    front-h(tr([Литература], [Literatura], [References]), list: true)
    render-bib(s("bibliography"), size: fs, leading: lead, entry-spacing: lead, hanging-indent: 2em)
  }
  if has(s("appendix")) {
    next()
    {
      counter(heading).update(0)
      set heading(numbering: (..ns) => if ns.pos().len() == 1 {
        [#tr([ПРИЛОГ], [PRILOG], [APPENDIX]) #ns.pos().first()]
      } else { numbering("1.1", ..ns.pos()) }, supplement: [])
      show heading.where(level: 1): h => block(sticky: true, below: pitch, context [#tr([ПРИЛОГ], [PRILOG], [APPENDIX]) #counter(heading).display("1") #h.body])
      s("appendix")
    }
  }
  if has(s("source-code")) {
    next()
    front-h(tr([Програмски код], [Programski kod], [Source code]), list: true)
    s("source-code")
  }
  if named and has(s("biography")) {
    next()
    front-h(tr([Биографија аутора], [Biografija autora], [Author biography]), list: true)
    s("biography")
  }
  let sign() = {
    v(24pt)
    [У #blank(private("sign_place")), #blank(private("sign_date")) године,]
    v(16pt)
    align(right, block(width: 40%, align(center, {
      line(length: 100%, stroke: .5pt)
      [потпис аутора]
    })))
  }
  let dec-title(c) = {
    v(14mm)
    align(center, strong(emph(c)))
    v(28pt)
  }
  let checkbox(selected: false) = box(width: 11pt, height: 11pt, stroke: .5pt, align(center, if selected { [×] }))
  if named {
    next()
    {
      set text(lang: "sr", size: fs)
      set par(justify: false, leading: 6pt, spacing: 6pt)
      dec-title([ИЗЈАВА АУТОРА О ОРИГИНАЛНОСТИ ДОКТОРСКЕ ДИСЕРТАЦИЈЕ])
      if has(s("declaration")) { s("declaration") } else {
        [Изјављујем да докторска дисертација под насловом:]
        v(8pt)
        meta.title
        v(8pt)
        [представља оригинално ауторско дело настало као резултат сопственог истраживачког рада.]
        parbreak()
        [Овом Изјавом такође потврђујем:]
        list([да сам једини аутор наведене докторске дисертације,], [да у наведеној докторској дисертацији нисам извршио/ла повреду ауторског нити другог права интелектуалне својине других лица.])
      }
      sign()
    }
    next()
    {
      set text(lang: "sr", size: fs)
      set par(justify: false, leading: 6pt, spacing: 6pt)
      dec-title([ИЗЈАВА АУТОРА О ИСТОВЕТНОСТИ ШТАМПАНЕ И ЕЛЕКТРОНСКЕ ВЕРЗИЈЕ ДОКТОРСКЕ ДИСЕРТАЦИЈЕ])
      if has(s("declaration-version")) { s("declaration-version") } else {
        [Изјављујем да су штампана и електронска верзија докторске дисертације под насловом:]
        v(8pt)
        meta.title
        v(8pt)
        [истоветне.]
      }
      sign()
    }
    next()
    {
      set text(lang: "sr", size: fs)
      set par(justify: false, leading: lead, spacing: lead)
      dec-title([ИЗЈАВА АУТОРА О ИСКОРИШЋАВАЊУ ДОКТОРСКЕ ДИСЕРТАЦИЈЕ])
      if has(s("declaration-licence")) { s("declaration-licence") } else {
        [Ја, #blank(if en or latn { if has(private("name_other")) { private("name_other") } else { candidate } } else { candidate }),]
        v(6pt)
        [#checkbox(selected: get("deposit") == "allow") дозвољавам]
        parbreak()
        [#checkbox(selected: get("deposit") == "deny") не дозвољавам]
        parbreak()
        [Универзитетској библиотеци у Крагујевцу да начини два трајна умножена примерка у електронској форми докторске дисертације под насловом:]
        parbreak()
        meta.title
        parbreak()
        [и то у целини, као и да по један примерак тако умножене докторске дисертације учини трајно доступним јавности путем дигиталног репозиторијума Универзитета у Крагујевцу и централног репозиторијума надлежног министарства, тако да припадници јавности могу начинити трајне умножене примерке у електронској форми наведене докторске дисертације путем преузимања.]
        parbreak()
        [Овом Изјавом такође]
        parbreak()
        [#checkbox(selected: get("reuse") == "allow") дозвољавам]
        parbreak()
        [#checkbox(selected: get("reuse") == "deny") не дозвољавам]
        parbreak()
        [припадницима јавности да тако доступну докторску дисертацију користе под условима утврђеним једном од следећих Creative Commons лиценци:]
        parbreak()
        for (i, (k, desc)) in (("by", "Ауторство"), ("by-sa", "Ауторство - делити под истим условима"), ("by-nd", "Ауторство - без прерада"), ("by-nc", "Ауторство - некомерцијално"), ("by-nc-sa", "Ауторство - некомерцијално - делити под истим условима"), ("by-nc-nd", "Ауторство - некомерцијално - без прерада")).enumerate() {
          [#checkbox(selected: get("license") == k) #(i + 1)) #desc]
          parbreak()
        }
        text(size: 9pt, [Уколико аутор не дозволи коришћење под условима Creative Commons лиценци, докторска дисертација може се користити у складу са одредбама Закона о ауторском и сродним правима.])
      }
      sign()
    }
  }
}
