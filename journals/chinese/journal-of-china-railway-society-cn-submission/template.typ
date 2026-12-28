#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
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
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x!=none and x!="" and x!=[]
  let blind=m("is_blind",d:false)
  let people=if blind {()} else {m("authors",d:())}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let keys=people.map(units).flatten().map(u=>u.name).dedup()
  let n(k)=str(keys.position(u=>u==k)+1)
  let names=people.map(a=>{
    let ids=units(a).map(u=>n(u.name)).dedup()
    [#a.name#if ids.len()>0 {super(ids.join(","))}]
  }).join([，])
  let affiliations=keys.map(k=>[#n(k). #k]).join([；])
  let (serif,latin,hei)=(zh-serif,latin-serif,zh-sans)
  let label-field(k,v)=if has(v) {[#strong(k)#v]} else {[]}
  let rows(k)=m(k).split("\n").map(row=>row.split("|")).filter(row=>row.len()==2 and has(row.last()))
  let lookup(entries,id)={
    let item=entries.find(v=>v.first()==id)
    if item==none {""} else {item.last()}
  }
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:61.39pt,y:70pt))
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  show raw.where(block:true):oni-raw-block
  let centered(t,font,sz,above:0pt,below:0pt,weight:"regular")=if has(t) {
    block(width:100%,above:above,below:below,sticky:true,{
      set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
      align(center,text(t,font:font,size:sz,top-edge:sz,bottom-edge:0pt,weight:weight))
    })
  }
  let field(k,v,english:false)=if has(v) {
    let sz=if english {10.5pt} else {9pt}
    block(width:100%,above:0pt,below:1pt,{
      set text(font:if english {latin} else {serif},size:sz,top-edge:sz,bottom-edge:0pt,lang:if english {"en"} else {"zh"})
      set par(first-line-indent:0pt,leading:15.72pt - sz,spacing:15.72pt - sz,justify:true)
      if english {text(k,font:serif)} else {k}
      v
    })
  }
  let bio(a,detail,k)=if a!=none and (has(detail) or has(a.at("email",default:""))) {
    [#k#a.name#if has(detail) {[#detail]}#if has(a.at("email",default:"")) {[　E-mail：#a.email]}]
  } else {[]}
  let first=people.first(default:none)
  let corr=people.find(a=>has(m("corresponding")) and a.name==m("corresponding"))
  let notes=if not blind {
    (label-field([基金项目：],m("funding")),bio(first,m("first_bio"),[第一作者：]),bio(corr,m("corresponding_bio"),[通信作者：])).filter(has)
  } else {()}
  show footnote.entry:set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  if notes.len()>0 {
    block(above:0pt,below:0pt,footnote(numbering:(_)=>[],notes.join(linebreak())))
    counter(footnote).update(0)
  }
  centered(m("title"),serif,18pt,below:8pt,weight:"bold")
  if not blind {
    centered(names,serif,16pt,below:6pt)
    if has(affiliations) {centered([（#affiliations）],serif,9pt,below:8pt)}
  }
  pad(x:20.25pt,{
    field([中文摘要：],s("abstract"))
    let zh=m("keywords_list",d:())
    if zh.len()>0 {field([中文关键词：],zh.join("；"))}
    let kinds=(label-field([中图分类号：],m("clc")),label-field([文献标志码：],m("document_code"))).filter(has)
    if kinds.len()>0 {field([],kinds.join([　　　]))}
    field([英文摘要：],s("abstract-en"),english:true)
    let en=m("keywords_en_list",d:())
    if en.len()>0 {field([英文关键词：],en.join("; "),english:true)}
  })
  v(9pt)
  set heading(numbering:"1.1")
  show heading:it=>context {
    let ct=counter(heading).at(it.location())
    let num=if it.numbering==none {[]} else {numbering(it.numbering,..ct)}
    let sz=if it.level==1 {14pt} else if it.level==2 {12pt} else {11pt}
    block(width:100%,sticky:true,above:8pt,below:5.25pt,{
      set par(first-line-indent:0pt,justify:false)
      text(font:hei,size:sz,top-edge:sz,bottom-edge:0pt,weight:"bold",[#num#if has(num) {h(.7em)}#it.body])
    })
  }
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context{set block(breakable:true);if measure(it,width:472.5pt).height < 120pt{block(breakable:false,it)}else{it}}
  show figure.caption:it=>context{
    let num=if it.numbering==none {[]} else {numbering(it.numbering,..it.counter.get())}
    block(sticky:it.kind == table,width:100%,align(center,{
      set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
      text(font:serif,size:9pt,[#it.supplement#if has(num) {h(.35em);num}#h(.65em)#it.body])
    }))
  }
  set figure(gap:6pt)
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  set table(stroke:none,inset:(x:4pt,y:3pt),align:center+horizon)
  show table:it=>{
    let head=it.children.first(default:none)
    if head!=none and head.func()==table.header and not it.children.any(c=>c.func() in (table.hline,table.vline)) {
      let args=it.fields()
      let body=args.remove("children")
      table(..args,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt),
        repeat:head.at("repeat",default:true)),..body.slice(1),table.hline(stroke:.8pt))
    } else {it}
  }
  show table:set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  s("body")
  if not blind and has(s("acknowledgements")) {
    block(above:15.75pt,[#strong[致谢：]#s("acknowledgements")])
  }
  let bib=slots.at("bib_entries",default:())
  let counterparts=rows("references_en")
  if bib.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    block(sticky:true,above:15pt,below:9pt,text(font:hei,size:12pt,weight:"bold",[参考文献：]))
    set text(font:serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,hanging-indent:20pt,leading:5.25pt,spacing:5.25pt,justify:false)
    {slots.at("bib_manual", default: none)}
    for (i,e) in bib.enumerate() {
      [#e.label#h(.5em)#if e.target!=none {label(e.target)}#e.body]
      let en=if e.lang.starts-with("zh") and e.at("type",default:"")=="article-journal" {lookup(counterparts,str(i+1))} else {""}
      if has(en) {linebreak();text(font:latin,en)}
      parbreak()
    }
  }
  if has(s("appendix")) {render-appendix(s("appendix"))}
}
