#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let param(k)=meta.at(k,default:"")
  let get(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(x=>x.name).filter(has).dedup()
  let endmode=param("note_mode")!="foot"
  let notes=()
  if named {
    for (k,title) in (("received_date","收稿日期"),("funding","基金项目"),("author_bio","作者简介")) {
      if has(param(k)) {notes.push([#strong[#title：]#param(k)])}
    }
  }
  let identity-note=notes.len()>0 and not endmode
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let note-label(n)=label("modern-law-note-"+str(n))
  let circled(n)=context {
    let anchors=query(footnote)
    let marker=anchors.at(n - 1,default:none)
    let local=if marker==none {n}else{
      let pg=marker.location().page()
      let count=anchors.slice(0,n).filter(a=>a.location().page()==pg).len()
      count - if identity-note and anchors.first().location().page()==pg {1}else{0}
    }
    numbering("①",calc.max(1,local))
  }
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:l=>if l.dest in targets {l.body}else{l}
  set footnote(numbering:if endmode {"1"}else{circled})
  set footnote.entry(separator:if endmode {[]}else{line(length:35%,stroke:.4pt)},clearance:if endmode {0pt}else{6pt},gap:if endmode {0pt}else{3pt},indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  show footnote.entry:it=>if endmode {[]}else{it}
  show footnote:f=>if endmode {
    context {
      let n=counter(footnote).at(f.location()).first()
      super(link(note-label(n),str(n)))
    }
  }else{f}
  let row(c,size:11pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,weight:"bold",where:left,below:10pt)
  if authors.len()>0 {
    row([#authors.map(a=>a.name).join("　")#if identity-note {footnote(numbering:_=>[],notes.join(linebreak()))}],size:12pt,where:right)
  }else if identity-note {footnote(numbering:_=>[],notes.join(linebreak()))}
  if units.len()>0 {row([（#units.join("；")）],size:10.5pt,where:right,below:8pt)}
  if endmode and notes.len()>0 {row(notes.join(linebreak()),size:9pt,below:5pt)}
  if has(get("abstract")) {row([#strong[摘 要：]#get("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],below:6pt)}
  let codes=()
  if has(param("classification")) {codes.push([中图分类号：#param("classification")])}
  if has(param("document_code")) {codes.push([文献标识码：#param("document_code")])}
  if codes.len()>0 {row(codes.join("　"),size:9pt,below:6pt)}
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set block(sticky:true,above:8pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  get("body")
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
  if has(get("appendix")) { render-appendix(get("appendix")) }
  if named and has(get("acknowledgements")) {row([#strong[致谢：]#get("acknowledgements")],above:6pt)}
  if endmode {
    context {
      let notes=query(footnote)
      if notes.len()>0 {
        row([注释],size:12pt,weight:"bold",above:6pt)
        for f in notes {
          let n=counter(footnote).at(f.location()).first()
          block(width:100%,{
            set text(size:10.5pt)
            set par(first-line-indent:0pt,hanging-indent:2em,leading:4pt,spacing:4pt)
            [#link(f.location(),str(n))#note-label(n) #f.body]
          })
        }
      }
    }
  }
  if has(get("bib_manual")) {
    row([参考文献],size:12pt,weight:"bold",above:6pt)
    get("bib_manual")
  }
  {
    set text(font:latin-serif,lang:"en")
    if has(param("title_en")) {row(param("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,above:10pt)}
    let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if names.len()>0 {row(names.join(", "),font:latin-serif,size:11pt,where:center)}
    let english-units=authors.map(a=>a.affiliation_list).flatten().map(x=>x.at("name_en",default:"")).filter(has).dedup()
    if english-units.len()>0 {row([(#english-units.join("; "))],font:latin-serif,size:10.5pt,where:center)}
    if has(get("abstract-en")) {row([#strong[Abstract:] #get("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key Words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
