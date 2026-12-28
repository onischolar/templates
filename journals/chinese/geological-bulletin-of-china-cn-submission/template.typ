#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let good(x) = x not in (none, "", [], [ ])
  let m(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let affiliations = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let institutes = affiliations.map(a => a.name).filter(good).dedup()
  let person(a, english: false) = {
    let pinyin = a.at("name_en", default: "")
    let units = a.at("affiliation_list", default: ()).map(x => x.name).filter(x => x in institutes).dedup()
    let suffix = units.map(x => str(institutes.position(y => x == y) + 1)).join(",")
    let label = if english and good(pinyin) { pinyin } else { a.name }
    [#label#if suffix != "" {super(suffix)}#if a.at("corresponding", default: false) {super([\*])}]
  }
  let institution-lines(english: false) = {
    let result = ()
    for (i,name) in institutes.enumerate() {
      let match = affiliations.find(x => x.name == name and good(x.at("name_en", default: "")))
      let desc = if english { if match!=none {match.name_en} else { none } } else {name}
      if good(desc) { result.push([#(i+1). #desc]) }
    }
    result
  }
  // A4 submission with a 17 x 23.5 cm content rectangle; the guide requests alternate-line input.
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 20mm, y: 31mm), numbering: "1", number-align: center+bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 10.5pt, spacing: 10.5pt, justify: true)
  let row(c, font: zh-serif, size: 10.5pt, weight: "regular", at: left, pitch: 21pt, after: 5pt, sticky: false) = {
    block(width: 100%, above: 0pt, below: after, sticky: sticky, {
      set text(font: font, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: at == left)
      align(at,c)
    })
  }
  if good(m("publication_doi")) { row([doi：#m("publication_doi")], font: latin-serif, size: 9pt, pitch: 15pt) }
  row(meta.title, font: zh-strong, size: 22pt, pitch: 31pt, at: center, after: 12pt, sticky: true)
  if people.len()>0 {
    row(people.map(a => person(a)).join("，"), size: 12pt, pitch: 21pt, at: center, after: 4pt)
    if people.any(a => good(a.at("name_en",default:""))) {
      row(people.map(a => person(a, english: true)).join(", "), font: latin-serif, size: 10.5pt, pitch: 18pt, at: center, after: 4pt)
    }
  }
  let cn = institution-lines()
  if cn.len()>0 { row([（#cn.join("；")）], size: 9pt, at: center, pitch: 15pt) }
  let en = institution-lines(english:true)
  if en.len()>0 { row([(#en.join("; "))], font:latin-serif, size:9pt, at:center, pitch:15pt) }
  if named {
    let notes = ()
    let dates = ()
    if good(m("received_date")) { dates.push([收稿日期：#m("received_date")]) }
    if good(m("revised_date")) { dates.push([修订日期：#m("revised_date")]) }
    if dates.len()>0 { notes.push(dates.join("；")) }
    for (k,lab) in (("funding","资助项目"),("author_bio","作者简介"),("corresponding_info","通信作者")) {
      if good(m(k)) { notes.push([#text(font:zh-strong)[#lab：]#m(k)]) }
    }
    if notes.len()>0 {
      show footnote.entry: set text(font: zh-serif, size: 9pt)
      show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify:true)
      footnote(numbering: _ => [], notes.join(linebreak()))
    }
  }
  if good(s("abstract")) { row([#text(font:zh-strong)[摘要：]#s("abstract")], size:10.5pt, pitch:19pt, after:4pt) }
  if meta.keywords_list.len()>0 { row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")], size:10.5pt, pitch:19pt, after:4pt) }
  if good(m("innovation")) { row([#text(font:zh-strong)[创新点：]#m("innovation")], size:10.5pt, pitch:19pt, after:4pt) }
  let codes = ()
  for (k,lab) in (("clc","中图分类号"),("document_code","文献标志码"),("article_number","文章编号")) {
    if good(m(k)) { codes.push([#lab：#m(k)]) }
  }
  if codes.len()>0 { row(codes.join(h(1em)), size:9pt, pitch:15pt, after:8pt) }

  if good(m("title_en")) {
    row(m("title_en"), font:latin-serif, size:16pt, weight:"bold", at:center,pitch:23pt,after:8pt,sticky:true)
  }
  if people.len()>0 and good(m("title_en")) {
    row(people.map(a => person(a,english:true)).join(", "), font:latin-serif, size:10.5pt, at:center,pitch:19pt)
  }
  if good(s("abstract-en")) { row([#strong[Abstract:] #s("abstract-en")], font:latin-serif, size:10.5pt, pitch:19pt) }
  if meta.keywords_en_list.len()>0 { row([#strong[Key words:] #meta.keywords_en_list.join("; ")], font:latin-serif, size:10.5pt, pitch:19pt) }
  if good(m("innovation_en")) { row([#strong[Highlights:] #m("innovation_en")],font:latin-serif,pitch:19pt) }
  if named and good(m("funding_en")) { row([#strong[Fund support:] #m("funding_en")],font:latin-serif,pitch:19pt) }

  set heading(numbering:"1.1.1")
  show heading: set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1): set text(size:12pt)
  show heading: set par(first-line-indent:0pt,leading:10.5pt,spacing:10.5pt,justify:false)
  show heading: set block(above:10.5pt,below:10.5pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:8pt,below:8pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption: set text(font:zh-serif,size:9pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:9pt)
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)

  s("body")
  if good(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and good(s("acknowledgements")) {
    heading(numbering:none)[致谢]
    s("acknowledgements")
  }
  // Manual mode displays only the authored English list and optional Chinese appendix.
  // It does not duplicate auto-generated bilingual reference entries.
  let manual = m("references_mode",default:"auto")=="manual"
  if manual {
    if good(s("bib_manual")) {
      heading(numbering:none)[References]
      render-bib(s("bib_manual"),size:9pt,leading:5pt)
    }
    if good(s("references-zh")) {
      heading(numbering:none)[附中文参考文献]
      render-bib(s("references-zh"),size:9pt,leading:5pt)
    }
  } else if good(s("bibliography")) {
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:9pt,leading:5pt)
  }
  if not manual and good(s("references-zh")){
    row([已填附中文参考文献，自动模式不另排此栏；请切换手工参考文献模式进行核对。])
  }
  if named and (good(m("author_contact")) or good(m("reviewers"))) {
    pagebreak(weak:true)
    row([联系方式及推荐审稿人],font:zh-strong,size:16pt,at:center,pitch:24pt,after:14pt)
    if good(m("author_contact")) {row([作者联系方式：#m("author_contact")])}
    if good(m("reviewers")) {row([推荐审稿人：#m("reviewers")])}
  }
}
