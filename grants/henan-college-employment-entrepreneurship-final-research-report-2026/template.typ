#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none {d}else{v}}
  let s(k,d:[])={let v=slots.at(k,default:d);if v==none {d}else{v}}
  let has(x)=x!=[] and x!=[ ] and x!=""
  let blind=m("is_blind",d:false)
  let authors=if blind {()}else{m("authors",d:())}
  let names=authors.map(x=>x.at("name",default:"")).filter(has)
  let title=m("title")
  let approval=if blind {""}else{m("approval-number")}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(a=>a.at("name",default:"")).filter(has).dedup()
  let keywords=m("keywords_list",d:())
  let abs=s("abstract")
  let bib=s("bibliography")
  let cn=zh-serif
  let flat(x,f:cn,z:12pt,b:false)={
    set text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:if b {"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
    x
  }
  let heading-label(x)=flat(x,z:12pt,b:true)
  let folio=context {align(center,flat(str(counter(page).get().first()),z:9pt))}
  set document(title:title,author:names)
  set page(paper:"a4",margin:(top:82.2pt,bottom:113.4pt,left:76.55pt,right:68.05pt),footer:folio,footer-descent:26.6pt)
  set text(font:cn,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:24pt,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:(..ns)=>{
    let vals=ns.pos()
    if vals.len()==1 {numbering("一、",vals.first())}
    else if vals.len()==2 {numbering("（一）",vals.last())}
    else if vals.len()==3 {numbering("1.",vals.last())}
    else {numbering("（1）",vals.last())}
  })
  show heading: h=>{
    let n=if h.numbering==none {[]}else{counter(heading).display(h.numbering)}
    block(width:100%,sticky:true,above:6pt,below:6pt,flat([#n #h.body],f:if h.level==1 {zh-sans}else{cn},z:if h.level==1 {14pt}else{12pt},b:h.level>1))
  }
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell: set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table.cell: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {let gap=text.size+par.leading; if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  show figure.caption:set block(sticky:true)
  show figure.caption:set text(font:cn,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  if has(approval) {block(width:100%,sticky:true,below:12pt,flat([课题批准号：#approval]))}
  block(width:100%,sticky:true,below:12pt,align(center,flat(title,f:zh-sans,z:18pt)))
  if units.len()>0 {block(width:100%,sticky:true,below:6pt,align(center,flat(units.join("；"),f:zh-kai,z:14pt)))}
  if names.len()>0 {block(width:100%,sticky:true,below:12pt,align(center,flat(names.join("；"),f:zh-kai,z:14pt)))}
  if has(abs) {
    block(width:100%,below:6pt,{
      set text(font:zh-fangsong)
      set par(first-line-indent:(amount:30pt,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
      [#text(font:zh-sans)[摘要：]#abs]
    })
  }
  if keywords.len()>0 {
    block(width:100%,below:6pt,pad(left:30pt,flat([#text(font:zh-sans)[关键词：]#keywords.join("；")],f:zh-fangsong)))
  }
  context if query(heading.where(outlined:true)).len()>0 {
    outline(title:heading-label([目　录]),depth:2,indent:1em)
  }
  s("body")
  if has(bib) {
    heading(numbering:none,outlined:false,[参考文献])
    render-bib(bib,size:12pt,leading:8.7pt,entry-spacing:8.7pt)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering:none,outlined:false,[附录])})}
}
