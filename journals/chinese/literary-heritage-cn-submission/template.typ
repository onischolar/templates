#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let size = 11.74pt
  let pitch = 18.2pt
  let lead = pitch - size
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(width: 595.28pt, height: 807.87pt, margin: (left: 63.85pt, right: 63.85pt, top: 82.8pt, bottom: 68pt),
    header-ascent: 16pt, footer-descent: 2pt,
    header: context block(width: 100%, {
      if here().page() == 1 {
        line(length: 100%, stroke: 2.8pt)
        v(1.5pt)
        line(length: 100%, stroke: 1pt)
      } else {
        align(center, text(font: zh-serif, size: 10.29pt,
          if calc.odd(here().page()) { [文学遗产] } else { meta.title }))
        v(1pt)
        line(length: 100%, stroke: .33pt)
      }
    }),
    footer: context align(if calc.odd(here().page()) { left } else { right },
      text(font: latin-serif, size: 10pt)[· #counter(page).get().first() ·]))
  set text(font: zh-serif, size: size, lang: "zh", top-edge: size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let section(..n) = {
    let p = n.pos()
    let k = p.last()
    if p.len() == 1 { [#numbering("一", k)　] }
    else if p.len() == 2 { [（#numbering("一", k)）] }
    else if p.len() == 3 { [#k. ] }
    else { [（#k）] }
  }
  set heading(numbering: section)
  show heading: hd => context {
    let n = if hd.numbering == none { [] } else { numbering(hd.numbering,..counter(heading).at(hd.location())) }
    block(width: 100%, sticky: true, above: 2 * pitch, below: pitch, {
      set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
      align(if hd.level == 1 { center } else { left },
        text(font: zh-sans, weight: if hd.level == 1 { "bold" } else { "regular" },
          size: if hd.level == 1 { 14.75pt } else { size }, [#n#hd.body]))
    })
  }
  let cite-targets = slots.bib_entries.filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and (l.dest in cite-targets) { l.body } else { l }
  let bio = if authors.len() == 0 { "" } else if g("author_bio") != "" { g("author_bio") } else {
    authors.map(a => [#a.name#if a.affiliation_list.len() > 0 {
      [，#a.affiliation_list.map(u => u.name).dedup().join("；")]
    }]).join("；")
  }
  let fund = not meta.is_blind and g("funding") != ""
  let has-bio = bio not in ("", [], none)
  let ack = not meta.is_blind and has("acknowledgements")
  let title-notes = (
    if fund { [基金项目：#g("funding")] },
    if ack { [致谢：#s("acknowledgements")] },
  ).filter(x => x != none)
  let meta-notes = int(title-notes.len() > 0)
  let circ(n) = if n <= 20 { numbering("①", n) } else { str(n) }
  set footnote.entry(separator: line(length: 25%, stroke: .33pt), gap: 3pt, clearance: 10pt)
  show footnote.entry: set text(font: zh-serif, size: 10.29pt, top-edge: 10.29pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 6.1pt, spacing: 6.1pt)
  let title = [#meta.title#if g("subtitle") != "" { [#linebreak()——#g("subtitle")] }]
  v(53.5pt, weak: false)
  block(width: 100%, sticky: true, above: 0pt, below: 36pt, {
    set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
    align(center, text(font: zh-serif, weight: "bold", size: 20.67pt, top-edge: 20.67pt, bottom-edge: 0pt,
      [#title#if title-notes.len() > 0 { footnote(numbering: _ => [\*], title-notes.join(linebreak())) }]))
  })
  if authors.len() > 0 {
    block(width: 100%, sticky: true, above: 7pt, below: 20pt,
      align(center, {
        text(font: zh-kai, size: 14.75pt, top-edge: 14.75pt, bottom-edge: 0pt, authors.map(a => a.name).join("　"))
    }))
  }
  let abstract-row(name, c) = if c not in (none, [], "") {
    block(width: 100%, inset: (left: 2em, right: 2em), above: 0pt, below: 0pt, {
      set text(font: zh-fangsong, size: size, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#text(font: zh-sans, weight: "bold")[#name]　#c]
    })
  }
  if has("abstract") { abstract-row("内容提要", s("abstract")) }
  if has("abstract") and meta.keywords_list.len() > 0 { v(lead) }
  if meta.keywords_list.len() > 0 { abstract-row("关键词", meta.keywords_list.join("　")) }
  if has("abstract") or meta.keywords_list.len() > 0 { v(lead) }
  show quote.where(block: true): q => block(width: 100%, inset: (left: 2em),
    text(font: zh-fangsong, size: size, q.body))
  set figure(numbering: "1", gap: 4pt)
  set figure.caption(separator: h(.8em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: lead, below: lead)
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set table(align: (x,y) => if y == 0 { center } else { left + top }, inset: 3pt)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)", number-align: right, supplement: [式])
  s("body")
  if has("appendix") { {
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    } }
  let manual-bib=slots.at("bib_manual",default:none)
  if other-style and (manual-bib not in (none,[],[ ],"") or slots.bib_entries.len()>0) {
    parbreak()
    slots.at("bibliography",default:none)
  } else if not other-style and manual-bib not in (none,[],[ ],"") {
    let lang=meta.at("lang",default:"zh-CN")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant"){[本刊採隨文註釋，不列文末參考文獻表。手錄書目仍保留於原稿，請將相關條目移入相應註釋。]}
      else if meta.at("lang_code",default:"zh")=="zh"{[本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。]}
      else{[This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.]}
    block(width:100%,above:5pt,below:5pt,text(notice))
  }
  if has-bio {
    block(width: 100%, above: pitch, text(font: zh-fangsong, size: size)[\[作者简介\] #bio])
  }
}
