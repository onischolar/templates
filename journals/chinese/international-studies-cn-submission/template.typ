#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%8E%B0%E4%BB%A3%E5%9B%BD%E9%99%85%E5%85%B3%E7%B3%BB/%E7%8E%B0%E4%BB%A3%E5%9B%BD%E9%99%85%E5%85%B3%E7%B3%BB.csl")
  let emit-auto = other-style and slots.bib_entries.len()>0
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("[1]"))
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let get(k) = meta.at(k, default: "")
  let plain(c) = {
    set par(first-line-indent: 0pt, justify: false)
    c
  }
  let tag(k, c) = {
    set text(font: zh-fangsong, size: 11pt)
    set par(first-line-indent: 0pt, leading: 9.5pt, spacing: 9.5pt)
    [#text(font:zh-sans, weight:"regular", k)#c]
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(width: 150mm, height: 225mm, margin:(x: 10mm, top: 15mm, bottom: 14mm), numbering:"1", number-align:bottom+center)
  set text(font: zh-serif, lang: "zh", size:11pt, top-edge:1em, bottom-edge:0pt)
  set par(first-line-indent:2em, justify:true, leading:10.3pt,spacing:10.3pt)
  set heading(numbering:(..ns) => {
    let p = ns.pos()
    if p.len()==1 {numbering("一、",p.last())}
    else if p.len()==2 {numbering("（一）",p.last())}
    else if p.len()==3 {numbering("1.",p.last())}
    else {numbering("（1）",p.last())}
  })
  show heading: set block(sticky:true, above:10.3pt, below:10.3pt)
  show heading: set par(first-line-indent:0pt)
  show heading.where(level:1): set text(font:zh-kai,size:16pt,weight:"regular")
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(font:zh-sans,size:11pt,weight:"regular")
  show heading.where(level:2): it => block(sticky:true,inset:(left:2em),it)
  show heading.where(level:3): set text(font:zh-serif,size:11pt,weight:"bold")
  show heading.where(level:4): set text(font:zh-serif,size:11pt)
  // The source uses footnotes only; suppress the engine’s links to the absent bibliography.
  let bibliography-targets = slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link: it => if not other-style and it.dest in bibliography-targets { it.body } else { it }
  set footnote.entry(separator:line(length:32%,stroke:.5pt), gap:4pt, clearance:9pt)
  show footnote.entry: set text(size:9pt,font:zh-serif,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry: it => { show super: s => s.body; it }
  show figure.where(kind:image): set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table): set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:10pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt)
  show figure.caption.where(position:top): set block(sticky:true)
  set figure.caption(separator:h(.55em))
  set table(align:left+top,stroke:none,inset:(x:2pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  align(center,plain(text(font:zh-sans,size:21pt,weight:"regular",meta.title)))
  if named and authors.len()>0 {
    align(center,plain(authors.map(a=>a.name).join("　")))
  }
  v(10.3pt)
  if "abstract" in slots {tag([〔提　要〕],slots.abstract)}
  if meta.keywords_list.len()>0 {tag([〔关 键 词〕],meta.keywords_list.join("、"))}
  if named and authors.len()>0 {
    let bios = authors.map(a=>{
      let info=(a.at("affiliation",default:""),a.at("biography",default:""),a.at("email",default:"")).filter(s=>s!="")
      [#a.name#if info.len()>0 { [，#info.join("，")] }]
    })
    tag([〔作者简介〕],bios.join(linebreak()))
    if get("author_contact")!="" {tag([〔联系方式〕],get("author_contact"))}
  }
  if get("clc")!="" {tag([〔中图分类号〕],get("clc"))}
  if "abstract" in slots {pagebreak(weak:true)}else{v(10.3pt)}
  slots.body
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
  let manual = slots.at("bib_manual", default: none)
  if emit-auto { parbreak(); slots.at("bibliography",default:none) } else if manual != none and manual != [] { footnote(manual) }
  if named and "acknowledgements" in slots {
    heading(numbering:none)[致谢]
    slots.acknowledgements
  }
  if "abstract-en" in slots or get("title_en")!="" {
    v(10.3pt)
    {
      set text(font:latin-serif,lang:"en",size:10.5pt)
      set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
      if get("title_en")!="" {block(sticky:true,text(font:latin-sans,weight:"bold",size:11pt,get("title_en")))}
      let names=authors.filter(a=>a.at("name_en",default:"")!="").map(a=>a.name_en)
      if names.len()>0 {block(names.join(", "))}
      if "abstract-en" in slots {block([#strong([Abstract: ])#slots.at("abstract-en")])}
      if meta.keywords_en_list.len()>0 {block([#strong([Keywords: ])#meta.keywords_en_list.join("; ")])}
    }
  }
}
