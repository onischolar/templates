#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued:(page,last)=>if page == 0 { none } else { block(width:100%,align(left,[续表 #counter(figure.where(kind:table)).display()])) })
  let present(v) = v not in (none,"",[],[ ])
  let v(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let departments = affiliations.map(a=>a.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let page-args = (paper:"a4",margin:(x:22mm,y:20mm),numbering:"1",number-align:bottom+center)
  set page(..page-args,columns:2)
  set columns(gutter:6mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.25pt,spacing:4.25pt,justify:true)
  let metadata(content,fs:9.5pt,face:zh-serif,w:"regular",al:left,after:4.5pt,sticky:false,italic:false) = block(width:100%,below:after,sticky:sticky,{
    set text(size:fs,font:face,weight:w,style:if italic {"italic"} else {"normal"})
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:al == left)
    align(al,content)
  })
  let print-author(a,en:false) = {
    let en-name = a.at("name_en",default:"")
    if en and present(en-name) { en-name } else { a.name }
    let ids = a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x in departments).dedup()
    if departments.len() > 1 and ids.len() > 0 { super(ids.map(x=>str(departments.position(n=>n == x)+1)).join(",")) }
  }
  let print-units(en:false) = {
    let out = ()
    for (i,label) in departments.enumerate() {
      let source=affiliations.find(x=>x.name == label and present(x.at("name_en",default:"")))
      let value=if en { if source != none { source.name_en } } else { label }
      if present(value) { out.push(if departments.len() > 1 { [#(i+1). #value] } else { value }) }
    }
    out.join(if en {"; "} else {"；"})
  }
  let front() = {
    metadata(meta.title,fs:20pt,face:zh-serif,w:"bold",al:center,after:10pt,sticky:true)
    if authors.len() > 0 {
      metadata(authors.map(a=>print-author(a)).join("，"),fs:13pt,al:center,after:7pt,sticky:true)
      if departments.len() > 0 { metadata([（#print-units()）],fs:8.5pt,al:center,after:9pt) }
    }
    if present(s("abstract")) { metadata([#strong[摘　要：]#s("abstract")],face:zh-kai) }
    if meta.keywords_list.len() > 0 { metadata([#strong[关键词：]#meta.keywords_list.join("；")]) }
    if present(v("clc")) { metadata([#strong[中图分类号：]#v("clc")]) }
    if present(v("title_en")) or present(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
      if present(v("title_en")) { metadata(v("title_en"),fs:14pt,face:latin-serif,w:"bold",al:center,after:8pt,sticky:true) }
      if authors.len() > 0 {
        metadata(authors.map(a=>print-author(a,en:true)).join(", "),fs:10pt,face:latin-serif,w:"bold",al:center,sticky:true)
        let orgs=print-units(en:true)
        if present(orgs) { metadata([(#orgs)],fs:8.5pt,face:latin-serif,al:center,italic:true,after:8pt) }
      }
      if present(s("abstract-en")) { metadata([#strong[Abstract: ]#s("abstract-en")],fs:10pt,face:latin-serif) }
      if meta.keywords_en_list.len() > 0 { metadata([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10pt,face:latin-serif,after:9pt) }
    }
  }
  let author-notes=()
  if not meta.is_blind {
    for (key,label) in (("funding","基金项目："),("author_bio","第一作者："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if present(v(key)) { author-notes.push([#strong[#label]#v(key)]) }
    }
  }
  let note-area() = block(width:100%,{
    set text(font:zh-serif,size:7.5pt)
    set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    line(length:80%,stroke:.5pt)
    for n in author-notes { n; parbreak() }
  })
  let body=s("body")
  let lead-heading=if present(body) { body.at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1) } else { none }
  let intro=lead-heading != none and lead-heading.body in ([引言],[前言])
  set heading(numbering:(..nums)=>{
    let a=nums.pos()
    if intro and a.len()==1 and a.first()==1 { [] }
    else { (a.first()-(if intro {1} else {0}),..a.slice(1)).map(str).join(".") }
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-kai,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:4.25pt,spacing:4.25pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:set align(left)
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.7pt,spacing:2.7pt,justify:false)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.25pt,spacing:2.25pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind == table {
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note != none { block(width:100%,above:3pt,align(left,text(size:7.5pt,p.note))) }
    p.footnotes
  })
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  context {
    // The current published article places both languages first, then two-column正文.
    // If the title/abstract is very long, use naturally splittable full-width pages instead of losing text in a parent float.
    let front-height=measure(block(width:100%,front()),width:166mm).height
    let note-height=if author-notes.len() > 0 { measure(note-area(),width:80mm).height } else { 0pt }
    if not present(body) {
      set page(..page-args,columns:1)
      front()
      if author-notes.len() > 0 { note-area() }
    } else {
      if front-height+note-height+45pt > 257mm {
        set page(..page-args,columns:1)
        if author-notes.len() > 0 and note-height < 50mm {
          place(bottom,float:true,clearance:5pt,note-area())
        }
        front()
        if author-notes.len() > 0 and note-height >= 50mm { note-area() }
        set page(..page-args,columns:2)
      } else {
        place(top,scope:"parent",float:true,clearance:7pt,block(width:100%,front()))
        if author-notes.len() > 0 { place(bottom,float:true,clearance:6pt,note-area()) }
      }
      body
    }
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
    if present(s("appendix")) { render-appendix(s("appendix")) }
    if not meta.is_blind and present(s("acknowledgements")) { heading(numbering:none)[致谢];s("acknowledgements") }
    if present(s("bibliography")) {
      let reference-block() = {
        metadata([参考文献：],fs:10.5pt,face:zh-strong,w:"bold",sticky:true)
        render-bib(s("bibliography"),size:8pt,leading:3.5pt,entry-spacing:3.5pt)
      }
      let bib-height = measure(block(width:100%,reference-block()),width:166mm).height
      if present(body) {
        if bib-height < 100mm {
          place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,reference-block()))
        } else {
          set page(..page-args,columns:1)
          reference-block()
        }
      } else { reference-block() }
    }
  }
}
