#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]), layout: p => {
    let captions = block(width:100%, sticky:p.above, align(left, p.captions))
    let body=if p.kind==image {align(center,p.body)} else {p.body}
    if p.above {
      p.words
      captions
      body
    } else {
      body
      captions
    }
    if p.note != none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  let get(k) = meta.at(k, default: "")
  let named = not meta.is_blind
  let authors = meta.authors
  let allunits = authors.map(a => a.affiliation_list).flatten()
  let names = allunits.map(u => u.name).filter(n => n != "").dedup()
  let units = names.map(n => allunits.find(u => u.name == n))
  let author-list(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => {
    let who = if en { let parts=a.name_en.split(" "); if parts.len()>1 {upper(parts.first())+" "+parts.slice(1).join(" ")}else{a.name_en} } else { a.name }
    let ids = a.affiliation_list.map(u => names.position(n => n == u.name)).filter(n => n != none).dedup()
    let marks = if names.len() > 1 { ids.map(n => str(n + 1)).join(",") } else { "" }
    let symbols = ""
    [#who#if marks + symbols != "" { super(marks + symbols) }]
  })
  let unit-list(en: false) = units.enumerate().map(((i,u)) => {
    let who = if en { u.at("name_en", default: "") } else { u.name }
    if who != "" { [#text(str(i+1)+". ")#who] }
  }).filter(u => u != none)
  let plain(c) = block({ set par(first-line-indent: 0pt,justify:false); c })
  let tag(k,c) = plain([#text(font: zh-sans, weight: "bold", k)#c])
  let notes = (
    if get("received_date")!="" or get("revised_date")!="" {[#strong[收稿日期：]#get("received_date")；#strong[修订日期：]#get("revised_date")]},
    if get("funding")!="" {[#strong[基金项目：]#get("funding")]},
    if get("author_bio")!="" {[#strong[作者简介：]#get("author_bio")]},
    if get("corresponding_info")!="" {[#strong[通信作者：]#get("corresponding_info")]},
    if slots.at("acknowledgements",default:none) not in (none,[]) {[\*#slots.acknowledgements]},
    if get("received_date")!="" or get("revised_date")!="" {[#strong[Received date: ]#get("received_date"); #strong[Revised date: ]#get("revised_date")]},
    if get("funding_en")!="" {[#strong[Foundation item: ]#get("funding_en")]},
    if get("corresponding_en")!="" {[#strong[Corresponding author: ]#get("corresponding_en")]},
  ).filter(n=>n!=none)
  set document(title:meta.title, author:if named{authors.map(a=>a.name)}else{()})
  set page(paper: "a4", margin: (x: 23mm, top: 25mm, bottom: 27mm), numbering: "1", number-align: center+bottom, footer-descent: 35%)
  set text(font: zh-serif, size:10pt, lang:"zh", top-edge:1em, bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true), justify:true, leading:3pt, spacing:3pt)
  let body=slots.body
  let first=body.fields().at("children",default:(body,)).find(c=>c.func()==heading and c.at("depth",default:1)==1)
  let has-intro=first!=none and first.body in ([引言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if has-intro {
      if n.len()==1 and n.first()==1 {return []}
      n.at(0) -= 1
    }
    numbering("1.1.1",..n)
  })
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:6pt, below:6pt, sticky:true)
  show heading.where(level:1): set text(font:zh-serif, size:12pt, weight:"regular")
  show heading.where(level:2): set text(font:zh-sans, size:10pt, weight:"bold")
  show heading.where(level:3): set text(font:zh-kai, size:10pt, weight:"regular")
  show heading.where(level:4): set heading(numbering:none)
  show heading.where(level:4): set text(font:zh-kai, size:10pt)
  show heading.where(level:5): set heading(numbering:none)
  set math.equation(numbering:"(1)", supplement:[式])
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(left)
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt, leading:4pt, spacing:4pt, justify:false)
  show figure.caption:set text(font:zh-serif, size:9pt, weight:"regular")
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:it=>block(width:100%,align(left,it))
  set table(inset:(x:4pt,y:3pt), align:left+top)
  show table:set text(font:zh-serif, size:9pt)
  show table:set par(first-line-indent:0pt, leading:4pt, spacing:4pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt, leading:3pt, spacing:3pt)
  align(left,plain([#text(font:zh-sans,size:18pt,weight:"bold",meta.title)#if named and slots.at("acknowledgements",default:none) not in (none,[]) {super("*")}#if named and notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}]))
  if named and notes.len()>0 {counter(footnote).update(0)}
  v(5pt)
  if named and authors.len()>0 {
    align(left,plain(text(font:zh-fangsong,size:14pt,author-list().join[, ])))
    for u in unit-list() {align(left,plain(text(size:8.5pt,u)))}
  }
  if named and units.len()>0 {v(4pt)}
  if "abstract" in slots {set text(size:9pt);tag([摘要: ],slots.abstract)}
  if meta.keywords_list.len()>0 {set text(size:9pt);tag([关键词: ],meta.keywords_list.join("; "))}
  if get("classification")!="" or get("document_code")!="" {set text(size:9pt);plain([#if get("classification")!=""{[#strong[中图分类号: ]#get("classification")]}#h(1em)#if get("document_code")!=""{[#strong[文献标识码: ]#get("document_code")]}])}
  {
    v(5pt)
    set text(font:latin-serif+zh-serif,lang:"en")
    let en=author-list(en:true)
    let eu=unit-list(en:true)
    if get("title_en")!="" {align(left,plain(text(size:13pt,weight:"bold",get("title_en"))));v(4pt)}
    if named and en.len()>0 {align(left,plain(text(size:10.5pt,en.join(", "))))}
    if named {for u in eu {align(left,plain(text(size:8.5pt,u)))};if eu.len()>0 {v(4pt)}}
    if "abstract-en" in slots {set text(size:9pt);plain([#strong[Abstract: ]#slots.at("abstract-en")])}
    if meta.keywords_en_list.len()>0 {set text(size:9pt);plain([#strong[Key words: ]#meta.keywords_en_list.join("; ")])}
  }
  v(4pt)
  body
  if "appendix" in slots {{
      let ap-content=slots.appendix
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
    }}
  if slots.bibliography not in (none,[]) or slots.at("bib_entries",default:()).len()>0{
    heading(numbering:none,level:2)[参考文献 References]
    render-bib(slots.bibliography,size:9pt,leading:3pt,entry-spacing:3pt,hanging-indent:2em)
  }
}
