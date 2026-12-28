#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let auth=if named {meta.authors}else{()}
  let raw=auth.map(a=>a.affiliation_list).flatten()
  let units=raw.map(x=>x.name).filter(has).dedup()
  let en-unit(u)={
    let a=raw.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none {a.name_en}else{""}
  }
  let person(a,en:false)={
    let n=if en {a.at("name_en",default:"")}else{a.name}
    let ix=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#n#if units.len()>1 and ix.len()>0 {super(ix.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let unit-line(en:false)=units.enumerate().filter(((i,u))=>not en or has(en-unit(u))).map(((i,u))=>[
    #if units.len()>1 {[(#(i+1)) ]}#if en {en-unit(u)}else{u}
  ]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:auth.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),columns:1,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.15pt,spacing:3.15pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  let front=block(width:100%,{
    row(meta.title,size:14pt,font:zh-kai,weight:"bold",where:center,below:8pt)
    if auth.len()>0 {row(auth.map(a=>person(a)).join("　"),size:10.5pt,where:center)}
    if units.len()>0 {row([#unit-line()],size:10.5pt,where:center,below:5pt)}
    if has(s("abstract")) {row([#strong[摘　要：]#s("abstract")],size:10.5pt,font:zh-kai)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("　")],size:10.5pt,font:zh-kai)}
    if has(g("clc")) {row([中图分类号：#g("clc")],size:10.5pt,font:zh-kai)}
    if has(g("jel")) {row([JEL 分类号：#g("jel")],size:10.5pt,font:zh-kai)}
    if has(g("title_en")) {row(g("title_en"),font:latin-serif,size:12pt,weight:"bold",where:center,above:10pt)}
    let ea=auth.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0 {row(ea.map(a=>person(a,en:true)).join(", "),font:latin-serif,size:11pt,where:center)}
    if units.any(u=>has(en-unit(u))) {row([(#unit-line(en:true))],font:latin-serif,size:9pt,where:center,below:4pt)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  })
  let note-fields=(("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信作者"))
  let notes=block(width:100%,{
    line(length:35%,stroke:0.5pt)
    for (key,label) in note-fields {
      if has(g(key)) {row([#label：#g(key)],size:8.5pt)}
    }
  })
  let has-notes=named and note-fields.any(((key,label))=>has(g(key)))
  front
  if has-notes {
    context {
      if measure(notes,width:160mm).height < 180pt {
        place(bottom,float:true,clearance:6pt,notes)
      } else {notes}
    }
  }
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1 {numbering("一、",n.first())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("(1)",n.last())}
  },supplement:[节])
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-kai,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-kai,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption.where(position:top):set text(size:9pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,stroke:0.4pt)
  show table.cell:set align(left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show footnote.entry:set text(font:zh-kai,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  s("body")
  if named and has(s("acknowledgements")) {
    heading(numbering:none)[致谢]
    s("acknowledgements")
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:12pt)
  }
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
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
}
