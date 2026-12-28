#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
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
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  let marker(n)=numbering("①",n)
  let note-label(n)=label("cjkx-endnote-"+str(n))
  set footnote(numbering:marker)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),marker(n)))
  }
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true,below:12pt)
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],below:9pt)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  show: oni-figures.with(layout:p=>{
    if p.kind==table {
      block(width:100%,sticky:true,below:4pt,{
        set text(font:zh-strong,size:10.5pt,weight:"bold")
        set par(first-line-indent:0pt,justify:false)
        grid(columns:(auto,1fr,auto),align:(left,center,right),p.number,p.title,hide(p.number))
        if p.translated!=none {align(center,p.translated)}
        if p.words!=none {p.words}
      })
      {
        set table.cell(stroke:(left:.4pt,right:none))
        show table.cell.where(x:0):set table.cell(stroke:(left:none,right:none))
        p.body
      }
    }else{
      if p.above {p.captions}
      p.body
      if not p.above {p.captions}
    }
    if p.note!=none {p.note}
    p.footnotes
  })
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  s("body")
  if signed and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")],above:6pt)}
  context {
    let notes=query(footnote)
    if notes.len()>0 {
      row([注释],font:zh-strong,weight:"bold",sticky:true,above:6pt,below:5pt)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4.5pt,spacing:4.5pt)
          [#marker(n)#note-label(n) #f.body]
        })
      }
    }
  }
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",sticky:true,above:8pt,below:5pt)
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,above:10pt,below:5pt,sticky:true)}
  if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  if has(s("appendix")) {
    pagebreak(weak:true)
    set page(numbering:none)
    row([《#meta.title》网络附录],size:14pt,font:zh-strong,weight:"bold",where:center,sticky:true,below:8pt)
    render-appendix(s("appendix"))
  }
  if authors.len()>0 or (signed and (has(m("funding")) or has(m("author_bio")) or has(m("corresponding_bio")))) {
    pagebreak(weak:true)
    set page(numbering:none)
    row([作者信息],size:16pt,font:zh-strong,weight:"bold",where:center,below:10pt)
    for a in authors {
      let en=a.at("name_en",default:"")
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let en-units=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(has).dedup()
      row([#a.name#if has(en) {[　#en]}],weight:"bold",sticky:true)
      if units.len()>0 {row(units.join("；"))}
      if en-units.len()>0 {row(en-units.join("; "),font:latin-serif)}
      if has(a.at("email",default:"")) {row(a.email,font:latin-serif)}
    }
    if has(m("funding")) {row([#strong[基金项目：]#m("funding")])}
    if has(m("author_bio")) {row([#strong[作者简介：]#m("author_bio")])}
    if has(m("corresponding_bio")) {row([#strong[通信作者：]#m("corresponding_bio")])}
  }
}
