#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none or x == "" { d } else { x }
  }
  let s(k) = slots.at(k, default: [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let enames = if named { meta.authors.map(a => a.at("name_en", default: a.name)) } else { () }
  let author = names.join(" · ")
  let author-en = enames.join(" · ")
  let doctor = g("degree_type", d: "masters") == "doctorate"
  let degree = if doctor { "박사" } else { "석사" }
  let advisor = if named { g("advisor") } else { "" }
  let advisor-en = if named { g("advisor_en") } else { "" }
  let members = if named { g("committee").split("\n").map(str.trim).filter(x => x != "") } else { () }
  let n = if doctor { 5 } else { 3 }
  let fs = float(g("body_size", d: "11")) * 1pt
  let lead = fs * (float(g("line_spacing", d: "1.8")) - 1)
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 3.5cm, y: 4cm), numbering: none, header: none, footer: none)
  set text(font: latin-serif, lang: "ko", region: "KR", size: fs, top-edge: 1em, bottom-edge: 0pt, fill: black)
  show regex("[\\p{Hangul}][\\p{Hangul}\\p{M}]*"): it => text(font:("신명조",)+latin-serif,it)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 2em, all: true), justify: true)
  let center-line(c, size: 16pt, weight: "bold") = align(center, {
    set text(size: size, weight: weight)
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 5pt)
    c
  })
  let title() = {
    center-line(meta.title, size: 20pt)
    if g("title_en") != "" {
      v(9pt)
      center-line(g("title_en"), size: 20pt)
    }
  }
  let date = g("conferral_date")
  let school = [한양대학교 대학원]
  v(8mm)
  center-line([#degree#("학위논문")])
  v(28mm)
  title()
  v(1fr)
  center-line(author)
  v(3.5cm)
  center-line(school)
  v(2.5cm)
  center-line(date)
  next()
  center-line([#degree#("학위논문")])
  v(18mm)
  title()
  v(1fr)
  center-line([지도교수 #advisor])
  v(12mm)
  center-line([이 논문을 #g("degree_field") #degree#("학위논문")으로 제출합니다.])
  v(1fr)
  center-line(date)
  v(1cm)
  center-line(school)
  v(1cm)
  center-line(g("department"))
  v(1.5cm)
  center-line(author)
  next()

  if named and "approval" in slots { s("approval") } else {
    v(10mm)
    center-line([이 논문을 #if author not in (none, "") { [#author 의 ] }#degree#("학위 논문")으로 인준함])
    v(3cm)
    center-line(date)
    v(2.5cm)
    align(center, block(width: 100%, {
      set text(size: 16pt, weight: "bold")
      set par(first-line-indent: 0pt, justify: false)
      grid(columns: (auto, 1fr, auto), column-gutter: 7mm, row-gutter: 10mm, align: left + top,
        ..range(n).map(i => (
          if i == 0 { [심사위원장:] } else { [심사위원:] },
          block(width: 100%, {
            members.at(i, default: "")
            line(length: 100%, stroke: .5pt)
          }),
          [(인)],
        )).flatten(),
      )
    }))
    v(1fr)
    center-line(school)
  }
  next()
  set page(numbering: "i", footer-descent: 40%,
    footer: context align(center, text(size: fs, [– #counter(page).display("i") –])))
  counter(page).update(1)
  set heading(numbering: (..ns) => {
    let a = ns.pos()
    if a.len() == 1 { [제#a.first()장] }
    else if a.len() == 2 { [제#a.last()절] }
    else { a.map(str).join(".") }
  })
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set text(weight: "bold")
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 13pt)
  show heading.where(level: 3): set text(size: fs)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt)
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [그림], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [표], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  set table(align: left + top)
  set math.equation(supplement: [식], numbering: "(1)")
  show link: set text(fill: black)
  let part(t,c) = {
    next()
    align(center, heading(numbering: none, t))
    c
  }
  if "abstract" in slots {
    align(center, heading(numbering: none, outlined: false, [차 례]))
    outline(title: none, indent: 1em)
    let list-page(t,k) = context {
      let target = figure.where(kind: k)
      if query(target).any(f => f.outlined) { part(t, outline(title: none, target: target)) }
    }
    list-page([표차례], table)
    list-page([그림차례], image)
    part([국문요지], {
      s("abstract")
      if meta.keywords.len() > 0 { v(lead); [주제어: #meta.keywords] }
    })
  }
  next()
  set page(numbering: "1", footer: context align(center, text(size: fs, [– #counter(page).display("1") –])))
  counter(page).update(1)
  {
    show heading.where(level: 1): it => { next(); align(center, it) }
    slots.body
  }
  if slots.bibliography not in (none, [], [ ]) {
    part([참고문헌], render-bib(slots.bibliography))
  }
  if "appendix" in slots {
    next()
    align(center, heading(numbering: none, [부록]))
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [부록])
    s("appendix")
  }
  if "index" in slots { part([색인], s("index")) }
  if "abstract-en" in slots {
    next()
    {
      set text(lang: "en", region: "US")
      align(center, heading(numbering: none, [ABSTRACT]))
      center-line(g("title_en"), size: 13pt)
      v(10pt)
      align(right, {
        set par(first-line-indent: 0pt, justify: false)
        if author-en not in (none, "") { author-en; linebreak() }
        if g("department_en") != "" { g("department_en"); linebreak() }
        [Graduate School of#linebreak()Hanyang University]
      })
      v(lead)
      s("abstract-en")
      if g("keywords_en") != "" { v(lead); [Keywords: #g("keywords_en")] }
    }
  }
  if named and "acknowledgements" in slots { part([감사의 글], s("acknowledgements")) }

  // Unsigned reference layouts. For submission, replace the two slots with the
  // student's actual signed HY-in declarations, without embedding official files.
  if "abstract" in slots or "declaration-originality" in slots or "declaration-ethics-en" in slots {
    next()
    set page(numbering: none, footer: none)
    if named and "declaration-originality" in slots { s("declaration-originality") } else {
      set text(size: 12pt)
      set par(leading: 6pt, spacing: 12pt, first-line-indent: 0pt)
      center-line([연구 윤리 서약서], size: 16pt)
      v(12pt)
      [본인은 한양대학교 대학원생으로서 이 학위논문 작성 과정에서 다음과 같이 연구 윤리의 기본원칙을 준수하였음을 서약합니다.]
      parbreak()
      [첫째, 지도교수의 지도를 받아 정직하고 엄정한 연구를 수행하여 학위논문을 작성한다.]
      parbreak()
      [둘째, 논문작성시 위조, 변조, 표절 등 학문적 진실성을 훼손하는 어떤 연구부정행위도 하지 않는다.]
      parbreak()
      [셋째, 논문작성시 논문유사도 검증시스템 “카피킬러”등을 거쳐야 한다.]
      v(1fr)
      center-line(g("ethics_date"), size: 12pt, weight: "regular")
      v(12pt)
      align(right, block(width: 78%, grid(columns: (auto, 1fr), align: left + top, column-gutter: 10pt, row-gutter: 10pt,
        [학위명:], degree,
        [학과:], g("department"),
        [지도교수:], advisor,
        [성명:], [#author #h(1fr) (서명)],
      )))
      v(1fr)
      center-line([한양대학교 대학원장 귀하], size: 14pt)
    }
    next()
    if named and "declaration-ethics-en" in slots { s("declaration-ethics-en") } else {
      set text(lang: "en", region: "US", size: 12pt)
      set par(leading: 6pt, spacing: 12pt, first-line-indent: 0pt)
      center-line([Declaration of Ethical Conduct in Research], size: 16pt)
      v(12pt)
      [I, as a graduate student of Hanyang University, hereby declare that I have abided by the following Code of Research Ethics while writing this dissertation thesis, during my degree program.]
      parbreak()
      [First, I have strived to be honest in my conduct, to produce valid and reliable research conforming with the guidance of my thesis supervisor, and I affirm that my thesis contains honest, fair and reasonable conclusions based on my own careful research under the guidance of my thesis supervisor.]
      parbreak()
      [Second, I have not committed any acts that may discredit or damage the credibility of my research. These include, but are not limited to: falsification, distortion of research findings or plagiarism.]
      parbreak()
      [Third, I need to go through with Copykiller Program (Internet based Plagiarism-prevention service) before submitting a thesis.]
      v(1fr)
      center-line(g("ethics_date_en"), size: 12pt, weight: "regular")
      v(12pt)
      grid(columns: (auto, 1fr), align: left + top, column-gutter: 10pt, row-gutter: 10pt,
        [Degree:], g("degree_en", d: if doctor { "Doctor" } else { "Master" }),
        [Department:], g("department_en"),
        [Thesis Supervisor:], advisor-en,
        [Name:], [#author-en #h(1fr) (Signature)],
      )
    }
  }
}
