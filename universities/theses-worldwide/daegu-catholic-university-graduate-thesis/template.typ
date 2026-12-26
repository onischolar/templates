#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], [ ])
  let phd = m("degree") == "doctor"
  let english = m("language") == "english"
  let degree = if phd { "박사" } else { "석사" }
  let name = if meta.is_blind { "" } else { meta.authors.map(a => a.name).first(default: "") }
  let private(k) = if meta.is_blind { "" } else { m(k) }
  let name-ko = if english { private("author_translation") } else { name }
  let name-en = if english { name } else { private("author_translation") }
  let title-ko = if english { m("title_ko") } else { m("title") }
  let title-en = if english { m("title") } else { m("title_en") }
  let a4 = m("paper_size") == "a4"
  let size = if a4 { (width: 210mm, height: 297mm) } else { (width: 190mm, height: 260mm) }
  let sheet = (..size, margin: if a4 { (top: 48mm, bottom: 48mm, x: 37mm) } else { (top: 30mm, bottom: 29mm, x: 27mm) })
  set document(title: m("title"), author: if name == "" { () } else { (name,) })
  set text(font: if english { latin-serif } else { ("신명조",) + zh-serif }, size: 11pt, lang: if english { "en" } else { "ko" }, region: if english { "US" } else { "KR" }, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 8.8pt, spacing: 8.8pt)
  let school = "대구가톨릭대학교 대학원"
  let title = m("title")
  let center-line(x, z: 14pt, sans: false, strong: true) = if x != "" and has(x) {
    block(width: 100%, {
      set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
      align(center, text(font: if sans { zh-sans } else { zh-serif }, weight: if strong { "bold" } else { "regular" }, lang: "ko", region: "KR", size: z, x))
    })
  }
  let advisor-name = if private("cosupervisor") != "" {
    private("supervisor") + (if private("supervisor") != "" { " • " } else { "" }) + private("cosupervisor")
  } else { private("supervisor") }
  page(..size, margin: (top: 30mm, bottom: 30mm, x: 35mm), numbering: none, header: none, footer: none, {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
    text([#degree 학위 논문], size: 14pt, weight: "bold", lang: "ko", font: zh-serif)
    v(1fr)
    center-line(title, z: 21pt)
    v(1fr)
    center-line(school, z: 16pt, sans: true)
    v(10mm)
    center-line(m("department"))
    v(10mm)
    center-line(if name-ko != "" { name-ko } else { name })
    v(15mm)
    if advisor-name != "" { center-line([지 도 교 수 #advisor-name]) }
    v(15mm)
    center-line(m("grant_date"))
  })
  page(..size, margin: (top: 50mm, bottom: 30mm, x: 35mm), numbering: none, header: none, footer: none, {
    center-line(title, z: 21pt)
    v(1fr)
    center-line(school, z: 16pt, sans: true)
    v(10mm)
    center-line(m("department"))
    v(10mm)
    center-line(if name-ko != "" { name-ko } else { name })
    v(1fr)
    center-line([이 논문을 #degree 학위 논문으로 제출함], z: 16pt)
    if advisor-name != "" { v(5pt); center-line([지도교수 #advisor-name]) }
    v(15mm)
    center-line(m("grant_date"))
  })
  if name != "" or m("department") != "" {
    page(..size, margin: (top: 40mm, bottom: 30mm, x: 30mm), numbering: none, header: none, footer: none, {
      center-line([#if name-ko != "" { [#name-ko 의 ] } #degree 학위 논문을 인준함], z: 21pt)
      v(20mm)
      set text(font: zh-serif, lang: "ko", region: "KR", size: 14pt, weight: "bold")
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 0pt)
      let n = if phd { if m("doctor_examiners") == "4" { 4 } else { 5 } } else { 3 }
      let members = if private("committee") == "" { () } else { private("committee").split("\n") }
      for i in range(n) {
        let person = if i == 0 { private("committee_chair") } else if i == n - 1 { private("supervisor") } else { members.at(i - 1, default: "") }
        grid(columns: (35mm, 1fr, auto), column-gutter: 5pt, align: left + top,
          [심 사 위 원], block(width: 100%, stroke: (bottom: .5pt), person), [인])
        if i == 0 or i == n - 1 { text(size: 10pt, if i == 0 { "(심사위원장)" } else { "(지도교수)" }) }
        if i < n - 1 { v(15mm) }
      }
      v(1fr)
      center-line(school, z: 16pt, sans: true)
      v(15mm)
      center-line(m("grant_date"))
    })
  }
  let words = if english { (toc: [Contents], tab: [List of Tables], fig: [List of Figures], bib: [References], app: [Appendix], ack: [Acknowledgements]) } else { (toc: [목차], tab: [표목차], fig: [그림목차], bib: [참고문헌], app: [부록], ack: [감사의 글]) }
  let nodes(x) = if x.has("children") { x.children } else { (x,) }
  let chapters = nodes(slots.body).any(x => x.func() == heading)
  let combine(a,b) = if has(a) { if has(b) and a != b { a + parbreak() + b } else { a } } else { b }
  let abs-ko = if english { s("abstract-ko") } else { combine(s("abstract"), s("abstract-ko")) }
  let abs-en = if english { combine(s("abstract"), s("abstract-en")) } else { s("abstract-en") }
  let front(t, body, listed: false) = {
    show heading: it => block(width: 100%, above: 0pt, below: 14pt, sticky: true, align(center, text(size: 14pt, weight: "bold", it.body)))
    heading(t, numbering: none, outlined: listed)
    body
    pagebreak(weak: true)
  }
  let abstract-page(cnt, en: false) = {
    set text(font: if en { latin-serif } else { ("신명조",) + zh-serif }, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" }, size: 10pt)
    let c(x,z:10pt,bold:false) = if has(x) and x != "" {
      block(width: 100%, {
        set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
        align(center, text(size: z, weight: if bold { "bold" } else { "regular" }, x))
      })
    }
    c(if en { if title-en != "" { upper(title-en) } else { upper(title) } } else { if title-ko != "" { title-ko } else { title } }, bold: true)
    v(10mm)
    c(if en { name-en } else { name-ko }, bold:true)
    v(10mm)
    if en {
      c(m("department_en"),z:9pt)
      c([The Graduate School, Daegu Catholic University],z:9pt)
      let ad = (private("supervisor_en"),private("cosupervisor_en")).filter(x=>x!="").join(" • ")
      if ad != "" { c([Advisor: #ad],z:9pt) }
    } else {
      c([#school #m("department")],z:9pt)
      if advisor-name != "" { c([(지도 교수 #advisor-name)],z:9pt) }
    }
    v(15mm)
    if not en { [(초록)] }
    cnt
    let kw = if en { if english { (meta.keywords_list + meta.keywords_en_list).dedup() } else { meta.keywords_en_list } } else {
      let extra = if m("keywords_ko") == "" { () } else { m("keywords_ko").split(regex("[,，;；]+")) }
      if english { extra } else { (meta.keywords_list + extra).dedup() }
    }
    if kw.len() > 0 { parbreak(); [#if en {[Keywords:]} else {[주요어:]} #kw.join(", ")] }
    pagebreak(weak: true)
  }
  if chapters or has(abs-ko) or has(abs-en) {
    set page(..sheet, numbering: "i", number-align: center+bottom, header: none)
    counter(page).update(1)
    let fmt(loc) = {
      let start = query(<dcu-body>).first(default: none)
      if start != none and loc.page() >= start.location().page() { "1" } else { "i" }
    }
    show outline.entry: it => link(it.element.location(), it.indented(it.prefix(), [
      #it.body() #h(.25em)#box(width: 1fr, it.fill)#h(.25em)#context numbering(fmt(it.element.location()), ..counter(page).at(it.element.location()))
    ]))
    if chapters {
      front(words.toc, outline(title: none, depth: 4, indent: 1em))
      context if query(figure.where(kind: table)).any(f => f.outlined) { front(words.tab, outline(title: none,target: figure.where(kind: table))) }
      context if query(figure.where(kind: image)).any(f => f.outlined) { front(words.fig, outline(title: none,target: figure.where(kind: image))) }
    }
    if has(abs-ko) { abstract-page(abs-ko) }
    if has(abs-en) { abstract-page(abs-en, en: true) }
  }
  set page(..sheet, numbering: "1", number-align: center+bottom, header: none)
  counter(page).update(1)
  [#metadata(none)<dcu-body>]
  set heading(supplement: if english { [Section] } else { [절] }, numbering: (..ns) => {
    let n = ns.pos()
    if english { numbering("1.1", ..n) } else if n.len() == 1 { numbering("I.", n.first()) } else { numbering("1.1",..n) }
  })
  show heading: it => {
    set text(weight: "bold", size: (14pt,12pt,11pt).at(it.level - 1,default:11pt))
    set par(first-line-indent: 0pt, leading: 7pt, spacing: 0pt, justify: false)
    block(width: 100%,sticky:true,above:14pt,below:8.8pt,it)
  }
  set figure(gap: 6pt, numbering: "1")
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  show table: set par(first-line-indent: 0pt, leading: 4pt)
  set math.equation(numbering: "(1)", supplement: if english { [Equation] } else { [식] })
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt)
  slots.body
  if has(s("bibliography")) {
    pagebreak(weak:true)
    heading(words.bib,numbering:none)
    render-bib(s("bibliography"),size:11pt,leading:8.8pt)
  }
  if has(s("appendix")) {
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 { [#words.app #numbering("A",n.first())] } else { numbering("A.1",..n) }
    })
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1) { heading(words.app,numbering:none) }
    s("appendix")
  }
  if not meta.is_blind and has(s("acknowledgements")) {
    pagebreak(weak:true)
    heading(words.ack,numbering:none)
    s("acknowledgements")
  }
}
