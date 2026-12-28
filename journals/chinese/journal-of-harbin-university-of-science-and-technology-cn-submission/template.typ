#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let present(v) = v not in (none,"",[],[ ])
  let v(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let departments = affiliations.map(a=>a.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let page-args = (paper:"a4",margin:(x:22mm,y:25mm),numbering:"1",number-align:bottom+center)
  set page(..page-args,columns:2)
  set columns(gutter:6mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.25pt,spacing:4.25pt,justify:true)
  let metadata(content,fs:9pt,face:zh-serif,w:"regular",al:left,after:4.5pt,sticky:false,italic:false) = block(width:100%,below:after,sticky:sticky,{
    set text(size:fs,font:face,weight:w,style:if italic {"italic"} else {"normal"})
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:al == left)
    align(al,content)
  })
  let print-author(a,en:false) = {
    let en-name = a.at("name_en",default:"")
    if en and present(en-name) {
      let parts=en-name.split(" ").filter(present)
      if a.name.contains(regex("\\p{Han}")) and parts.len()>1 {[#upper(parts.first()) #parts.slice(1).join("")]}else{en-name}
    } else { a.name }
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
    metadata(meta.title,fs:18pt,face:zh-strong,w:"bold",al:center,after:10pt,sticky:true)
    if authors.len() > 0 {
      metadata(authors.map(a=>print-author(a)).join("，"),fs:12pt,face:zh-fangsong,al:center,after:7pt,sticky:true)
      if departments.len() > 0 { metadata([（#print-units()）],fs:8.5pt,al:center,after:9pt) }
    }
    if present(s("abstract")) { metadata([#strong[摘　要：]#s("abstract")],face:zh-kai,sticky:meta.keywords_list.len()>0) }
    if meta.keywords_list.len() > 0 { metadata([#strong[关键词：]#meta.keywords_list.join("；")]) }
    if present(v("clc")) or present(v("document_code")) {
      metadata({
        if present(v("clc")){[#strong[中图分类号：]#v("clc")]}
        if present(v("document_code")){h(2em);[#strong[文献标志码：]#v("document_code")]}
      })
    }
    if present(v("title_en")) or present(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
      if present(v("title_en")) { metadata(v("title_en"),fs:12pt,face:latin-serif,w:"bold",al:center,after:8pt,sticky:true) }
      if authors.len() > 0 {
        metadata(authors.map(a=>print-author(a,en:true)).join(", "),fs:10pt,face:latin-serif,w:"regular",al:center,sticky:true)
        let orgs=print-units(en:true)
        if present(orgs) { metadata([(#orgs)],fs:8.5pt,face:latin-serif,al:center,after:8pt,sticky:present(s("abstract-en"))) }
      }
      if present(s("abstract-en")) { metadata([#strong[Abstract: ]#s("abstract-en")],fs:9pt,face:latin-serif,sticky:meta.keywords_en_list.len()>0) }
      if meta.keywords_en_list.len() > 0 { metadata([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:9pt,face:latin-serif,after:9pt) }
    }
  }
  let author-notes=()
  if not meta.is_blind {
    for (key,label) in (("received_date","收稿日期："),("funding","基金项目："),("author_bio","第一作者："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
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
  let endnote-target(n)=label("hrbust-endnote-"+str(n))
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:4.25pt,spacing:4.25pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:set align(left)
  show heading.where(body:[引言]):set heading(numbering:none)
  show heading.where(body:[引言]):it=>block(above:7pt,below:7pt,sticky:true,[0 引言])
  show heading.where(body:[前言]):set heading(numbering:none)
  show heading.where(body:[前言]):it=>block(above:7pt,below:7pt,sticky:true,[0 前言])
  show ref:it=>{if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}}
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:8.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:2.7pt,spacing:2.7pt,justify:false)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.25pt,spacing:2.25pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    p.words
    if p.kind == table {
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note != none { block(width:100%,above:3pt,align(left,text(size:7.5pt,p.note))) }
    // All explanatory notes are printed once in the document endnote list.
  })
  set footnote(numbering:"①")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry: it=>none
  show footnote: f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(endnote-target(n),numbering("①",n)))
  }
  set math.equation(numbering:"(1)",number-align:end)
  context {
    // The submission rules specify five-size double-column body; give long bilingual front natural pagination.
    let front-height=measure(block(width:100%,front()),width:166mm).height
    let note-height=if author-notes.len()>0 {measure(note-area(),width:80mm).height}else{0pt}
    if not present(body) {
      set page(..page-args,columns:1)
      if author-notes.len()>0 and note-height < 45mm {place(bottom,float:true,clearance:6pt,note-area())}
      front()
      if author-notes.len()>0 and note-height >= 45mm {note-area()}
      if present(body){body}
    } else if front-height + note-height + 50pt > 247mm {
      set page(..page-args,columns:1)
      if author-notes.len()>0 and note-height < 45mm {place(bottom,float:true,clearance:6pt,note-area())}
      front()
      if author-notes.len()>0 and note-height >= 45mm {note-area()}
      set page(..page-args,columns:2)
      body
    } else {
      place(top,scope:"parent",float:true,clearance:7pt,block(width:100%,front()))
      if author-notes.len()>0 {place(bottom,float:true,clearance:6pt,note-area())}
      body
    }
    if present(s("appendix")){render-appendix(s("appendix"))}
    if not meta.is_blind and present(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
    context{
      let notes=query(footnote)
      if notes.len()>0{
        metadata([注释：],fs:10.5pt,face:zh-strong,w:"bold",sticky:true)
        for f in notes{
          let n=counter(footnote).at(f.location()).first()
          block(width:100%,{
            set text(font:zh-serif,size:9pt)
            set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
            [#numbering("①",n)#endnote-target(n) #f.body]
          })
        }
      }
    }
    if present(s("bibliography")) {
      metadata([参考文献：],fs:10.5pt,face:zh-strong,w:"bold",sticky:true)
      set par(justify:false)
      render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)
    }
  }
}
