#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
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
  let line(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  let marker(n)=numbering("①",n)
  let note-label(n)=label("shjyky-endnote-"+str(n))
  set footnote(numbering:marker)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),marker(n)))
  }
  line(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true,below:6pt)
  if has(m("subtitle")) {line([——#m("subtitle")],size:14pt,where:center,sticky:true)}
  if authors.len()>0 {line(authors.map(a=>a.name).join("　"),where:center,below:6pt)}
  if has(s("abstract")) {line([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {line([#strong[关键词：]#meta.keywords_list.join("；")],below:9pt)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold")
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  s("body")
  if has(s("appendix")) {
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [（#app-item-number(n)）])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if signed and has(s("acknowledgements")) {line([#strong[致谢：]#s("acknowledgements")],above:6pt)}
  if signed and has(m("funding")) {line([\* #m("funding")],size:10.5pt,above:6pt)}
  context {
    let notes=query(footnote)
    if notes.len()>0 {
      line([注释：],font:zh-strong,weight:"bold",sticky:true,above:6pt)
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
    line([参考文献：],font:zh-strong,weight:"bold",sticky:true,above:6pt)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if authors.len()>0 {
    line([作者信息：],font:zh-strong,weight:"bold",sticky:true,above:6pt)
    for a in authors {
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      line([#a.name#if units.len()>0 {[　#units.join("；")]}],size:10.5pt)
      if has(a.at("email",default:"")) {line(a.email,size:10.5pt,font:latin-serif)}
    }
    if has(m("contact_address")) {line(m("contact_address"),size:10.5pt)}
    if has(m("contact_phone")) {line(m("contact_phone"),size:10.5pt)}
  }
}
