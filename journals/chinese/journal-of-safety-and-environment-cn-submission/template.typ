#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let cn = latin-serif + zh-serif
  let hei = zh-strong
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [])
  let field(k) = meta.at(k, default: "")
  let units-all = authors.map(a => a.affiliation_list).flatten()
  let units = units-all.map(u => u.name).dedup()
  let names(en: false) = authors.map(a => {
    let name = a.at(if en {"name_en"} else {"name"}, default: "")
    let ix = a.affiliation_list.map(u => str(units.position(x => x == u.name) + 1)).dedup()
    if name != "" { [#name#if units.len() > 1 and ix.len() > 0 {super(ix.join(","))}] }
  }).filter(a => a != none).join(if en {[, ]} else {[，]})
  let addresses(en: false) = {
    let lines = units.enumerate().map(((i,u)) => {
      let english = units-all.find(x => x.name == u and x.at("name_en", default: "") != "")
      let n = if en {if english == none {""} else {english.name_en}} else {u}
      if n != "" { [#if units.len() > 1 {[#(i+1) ]}#n] }
    }).filter(x => x != none)
    if lines.len() > 0 { [(#lines.join(if en {[; ]} else {[；]}))] }
  }
  let row(body, font:cn, size:10.5pt, pitch:16pt, weight:"regular", edge:left, after:0pt) = if body not in (none, [], "") {
    block(width:100%, below:after, {
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:edge==left,leading:pitch - size,spacing:pitch - size)
      align(edge,body)
    })
  }
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:24mm,bottom:24mm),
    numbering:"1",number-align:center,header:none)
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:21pt,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  show link: set text(fill:black)
  show footnote.entry: set text(font:cn,size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let notes = (("first_bio","作者简介："),("first_phone","第一作者电话："),("first_email","第一作者E-mail："),
    ("corresponding_bio","通信作者简介："),("corresponding_phone","通信作者电话："),("corresponding_email","通信作者E-mail："),
    ("funding","基金项目：")).filter(((k,t))=>field(k)!="")
  row([#meta.title#if not blind and notes.len()>0 { footnote(numbering: _ => text("*"), notes.map(((k,t))=>[#t#field(k)]).join(linebreak())) }],
    font:hei,size:15pt,pitch:22pt,weight:"bold",edge:center,after:7pt)
  if not blind and notes.len()>0 { counter(footnote).update(0) }
  if authors.len()>0 {
    row(names(),font:zh-kai,size:10.5pt,pitch:16pt,edge:center)
    row(addresses(),size:9pt,pitch:14pt,edge:center,after:6pt)
  }
  if has("abstract") { row([#strong[摘　要：]#s("abstract")],font:zh-fangsong,size:9pt,pitch:14pt) }
  if meta.keywords_list.len()>0 { row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:14pt) }
  if field("classification")!="" { row([中图分类号：#field("classification")],size:9pt,pitch:14pt,after:5pt) }
  set heading(numbering:"1.1.1")
  show heading: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show heading: set text(font:hei,size:10.5pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:1): set block(above:4pt,below:5.5pt,sticky:true)
  show heading.where(level:2): set block(above:5.5pt,below:5.5pt,sticky:true)
  show heading.where(level:3): set block(above:5.5pt,below:5.5pt,sticky:true)
  show heading.where(level:4): set block(above:5.5pt,below:5.5pt,sticky:true)
  // The journal begins its introduction at 0 and uses decimal hierarchy afterward.
  let body = slots.body
  let first = body.fields().at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let zero = first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..n)=>{
    let numbers=n.pos()
    if zero and numbers.len()>0 { numbers.at(0)=numbers.first()-1 }
    numbers.map(str).join(".")
  })
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  set figure.caption(separator:h(.45em))
  show figure.caption: set text(font:cn,size:9pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set align(center)
  show figure.caption.where(position:top): set block(sticky:true)
  set table(align:(x,y)=>if x==0 {left+top} else {center+top},inset:(x:3pt,y:3pt),stroke:none)
  show table.cell: set text(font:cn,size:9pt)
  show table.cell: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show table:t=>{
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline) {
      table(columns:t.columns,align:t.align,inset:t.inset,stroke:none,
        table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.75pt))
    } else {t}
  }
  body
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
  if not blind and has("acknowledgements") { row([#strong[致谢：]#s("acknowledgements")]) }
  let translations=field("reference_translation").split("\n").map(l=>l.split("｜")).filter(v=>v.len()==2)
  if slots.bib_entries.len()>0 or has("bibliography") {
    heading(numbering:none)[参考文献（References）：]
    set text(font:cn,size:9pt)
    if slots.bib_entries.len()>0 {
      let manual=slots.at("bib_manual", default: none);if manual not in (none,[],[ ]){render-bib(manual,size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:18pt)}
      oni-bib-default(mode:"hanging",entries:slots.bib_entries.map(e=>{
        let t=translations.find(x=>x.first()==e.key and x.last()!="")
        if e.lang=="zh" and t!=none {e.insert("body",[#e.body#linebreak()#text(t.last(),font:latin-serif)])}
        e
      }),hanging-indent:18pt,leading:5pt,entry-spacing:5pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:18pt)}
  }
  if field("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0 {
    v(9pt)
    row(field("title_en"),font:latin-serif,size:14pt,pitch:20pt,weight:"bold",edge:center,after:5pt)
    if authors.len()>0 {
      row(names(en:true),font:latin-serif,size:9pt,pitch:14pt,edge:center)
      row(addresses(en:true),font:latin-serif,size:9pt,pitch:14pt,edge:center,after:5pt)
    }
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif+zh-serif,size:9pt,pitch:14pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:14pt)}
  }
}
