#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let has(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let S(k)=slots.at(k,default:[])
 let A(a)=a.affiliation_list.at(0,default:none)
 let unit(a)=if A(a)!=none{A(a).name}
 let units=authors.map(unit).filter(has).dedup()
 set page(paper:"a4",margin:(x:23mm,y:25.4mm),header:none,footer:none,numbering:none)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
 set par(leading:5pt,spacing:5pt,justify:true,first-line-indent:(amount:2em,all:true))
 set heading(numbering:"1.")
 show heading:it=>context{
  let ns=counter(heading).at(it.location())
  let three=query(heading.where(level:3)).len()>0
  let prefix=if it.supplement==[附录] {numbering(it.numbering,..ns)} else if it.level==1{numbering("一、",ns.last())}
   else if it.level==2 and three{numbering("（一）",ns.last())}
   else if it.level<=3{numbering("1.",ns.last())}
   else{numbering("（1）",ns.last())}
  block(sticky:true,above:if it.level==1{9pt}else{6pt},below:4pt,
   text(font:zh-sans,weight:"bold",[#prefix #it.body]))
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.5em)])
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.caption:set text(size:10pt)
 show figure.caption:set align(center)
 let head(t,sz:17pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,above:4pt,below:9pt,t))
 }
 let field(label,v)=if has(v){block(above:4.5pt,below:4.5pt,[#strong(label)#v])}
 let sec(t)=block(sticky:true,above:10pt,below:5pt,text(font:zh-sans,weight:"bold",t))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:27%,stroke:.45pt),clearance:7pt,gap:3pt,indent:0pt)
 show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
 {
  set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  head(meta.title)
  if has(f("subtitle")){head(f("subtitle"),sz:13pt)}
  if authors.len()>0 {
   align(center,block(above:4pt,below:5pt,authors.map(a=>{
    let u=unit(a)
    [#a.name#if has(u) and units.len()>1{super(str(units.position(x=>x==u)+1))}]
   }).join("　")))
   if units.len()>0{
    align(center,block(above:2pt,below:6pt,[（#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；")）]))
   }
  }
  field("摘 要：",S("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  field("中图分类号：",f("clc"))
  field("文献标识码：",f("document_code"))
  if named{
   for (label,v) in (("作者简介：",f("bio")),("联系电话：",f("phones")),("基金项目：",f("funding"))){
    if has(v){footnote([#label#v])}
   }
   if has(S("acknowledgements")){footnote(S("acknowledgements"))}
  }
 }
 v(5pt)
 slots.body
 if has(S("appendix")){render-appendix(S("appendix"))}
 if slots.at("bibliography",default:none) not in (none,[]){
  sec[参考文献]
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,hanging-indent:1em)
  render-bib(slots.bibliography)
 }
 if has(S("abstract-en")) or has(f("title_en")) or meta.keywords_en_list.len()>0{
  pagebreak(weak:true)
  set text(lang:"en",font:latin-serif)
  set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  if has(f("title_en")){head(f("title_en"),sz:13pt,face:latin-serif)}
  field("Abstract: ",S("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Key words: ",meta.keywords_en_list.join("; "))}
 }
}
