#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let get(k) = meta.at(k, default: "")
  let named = not meta.is_blind
  let authors = meta.authors
  let allunits = authors.map(a => a.affiliation_list).flatten()
  let names = allunits.map(u => u.name).filter(n => n != "").dedup()
  let units = names.map(n => allunits.find(u => u.name == n))
  let author-list(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => {
    let who = if en { a.name_en } else { a.name }
    let ids = a.affiliation_list.map(u => names.position(n => n == u.name)).filter(n => n != none).dedup()
    let marks = if names.len() > 1 { ids.map(n => str(n + 1)).join(",") } else { "" }
    let symbols = if a.at("corresponding", default: false) { "①" } else { "" }
    [#who#if marks + symbols != "" { super(marks + symbols) }]
  })
  let unit-list(en: false) = units.enumerate().map(((i,u)) => {
    let who = if en { u.at("name_en", default: "") } else { u.name }
    if who != "" { [#if names.len() > 1 { text(str(i+1)+". ") }#who] }
  }).filter(u => u != none)
  let plain(c) = block({ set par(first-line-indent: 0pt,justify:false); c })
  let tag(k,c) = plain([#text(font: zh-sans, weight: "bold", k)#c])
  let notes = (
    if get("funding") != "" { [#text("*") #get("funding")] },
    if get("first_author_email") != "" { [第一作者，Email: #get("first_author_email")] },
    if get("corresponding_info") != "" { [① 通信作者：#get("corresponding_info")] },
  ).filter(n => n != none)
  set document(title:meta.title, author:if named{authors.map(a=>a.name)}else{()})
  set page(paper: "a4", margin: (x: 23mm, top: 25mm, bottom: 27mm), numbering: "1", number-align: center+bottom, footer-descent: 35%)
  set text(font: zh-serif, size:12pt, lang:"zh", top-edge:1em, bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true), justify:true, leading:6pt, spacing:6pt)
  let body = slots.body
  let first = body.fields().at("children", default: (body,)).find(c => c.func() == heading and c.at("depth", default: 1) == 1)
  let has-intro = first != none and first.body in ([引言], [Introduction])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if has-intro {
      if n.len() == 1 and n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1.1", ..n)
  })
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:6pt, below:6pt, sticky:true)
  show heading.where(level:1): set text(font:zh-sans, size:14pt, weight:"bold")
  show heading.where(level:2): set text(font:zh-sans, size:12pt, weight:"bold")
  show heading.where(level:3): set text(font:zh-kai, size:12pt, weight:"regular")
  show heading.where(level:4): set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(font:zh-kai, size:10.5pt)
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set heading(numbering:none)
  set math.equation(numbering:"(1)", supplement:[式])
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt, leading:4pt, spacing:4pt, justify:false)
  show figure.caption:set text(font:zh-serif, size:9pt, weight:"regular")
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption: set block(width:100%, sticky:true)
  show figure.caption: set align(center)
  set table(inset:(x:4pt,y:3pt), align:left+top)
  show table:set text(font:zh-serif, size:9pt)
  show table:set par(first-line-indent:0pt, leading:4pt, spacing:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt, leading:3pt, spacing:3pt)
  align(center,plain([#text(font:zh-sans,size:22pt,weight:"bold",meta.title)#if named and get("funding")!="" {super("*")}#if named and notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}]))
  if named and notes.len()>0 {counter(footnote).update(0)}
  if named and authors.len()>0 {
    align(center,plain(text(font:zh-fangsong,size:14pt,author-list().join[， ])))
    let us=unit-list()
    if us.len()>0 {align(center,plain(text(size:10.5pt,[(#us.join[； ])])))}
  }
  if "abstract" in slots {
    block(width:100%,inset:(x:1em),[#text(font:zh-sans,weight:"bold")[摘要]#h(1em)#slots.abstract])
  }
  if meta.keywords_list.len()>0 {tag([关键词　],meta.keywords_list.join("；"))}
  if get("classification")!="" or get("document_code")!="" {plain([#if get("classification")!=""{[#strong[中图分类号]#h(.5em)#get("classification")]}#h(1em)#if get("document_code")!=""{[#strong[文献标识码]#h(.5em)#get("document_code")]}])}
  body
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if "appendix" in slots { render-appendix(slots.appendix) }
  if slots.bibliography not in (none,[]) or slots.at("bib_entries",default:()).len()>0{
    heading(numbering:none,level:2)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt,hanging-indent:2em)
  }
  {
    set text(font:latin-serif+zh-serif,lang:"en")
    let en=author-list(en:true)
    let eu=unit-list(en:true)
    if get("title_en")!="" or (named and en.len()>0) {
      if get("title_en") != "" { block(sticky: true, align(center, plain(text(size: 14pt, weight: "bold", get("title_en"))))) }
      if named and en.len()>0 {align(center,plain(text(size:11pt,en.join(", "))))}
      if named and eu.len()>0 {align(center,plain(text(size:10.5pt,[(#eu.join[; ])])))}
    }
    if "abstract-en" in slots {
      tag([Abstract　],slots.at("abstract-en"))
    }
    if meta.keywords_en_list.len()>0 {tag([Keywords: ],meta.keywords_en_list.join("; "))}
  }
}

