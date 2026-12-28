#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let names=if b{()}else{meta.authors.map(x=>x.name)}
  let s=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let has(k)=k in slots and slots.at(k)!=[]
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let br()=pagebreak(weak:true)
  let setup(mm)=(
    paper:"a4", margin:(top:mm.at(0),bottom:mm.at(1),left:mm.at(2),right:mm.at(3)),
    numbering:none, header:none, footer:none
  )
  let body-conf=setup((19.39mm,27.48mm,27.25mm,7.36mm))
  let en-paper=setup((25mm,20mm,25mm,20mm))
  let cent(c,n:10.5pt,f:s,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:n / 2,spacing:0pt)
    text([#c],size:n,font:f,weight:w)
  })
  let gridfields(xs)=align(center,block(width:83%,grid(columns:(83pt,1fr),column-gutter:12pt,row-gutter:13pt,align:left+top,
    ..xs.map(((k,v))=>(text(k,font:s,size:16pt),
      block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),text(v,size:16pt,font:s)))).flatten())))
  let fol(form,shift:0pt,down:0pt)=context align(center,move(dx:shift,dy:down,text(counter(page).display(form),font:latin-serif,size:10.5pt)))
  let section(t,above:0pt,below:15.75pt,original:none)={
    show heading:it=>block(width:100%,sticky:true,inset:(top:above),below:below,cent(it.body,n:15pt,f:hei,w:"bold"))
    let h=heading(t,numbering:none,outlined:true);if original==none{h}else{labelled-heading(original,h)}
  }
  let abtag(c)=heading(c,numbering:none,outlined:true)
  let abstract-row(t,txt,f:zh-kai)=block({
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    text(t,font:if f==latin-serif{latin-serif}else{hei},weight:"bold")
    h(.3em);text(txt,font:f)
  })
  let chno(..a)={
    let g=a.pos()
    if g.len()==1{[#g.first()#h(.65em)]}
    else{[#numbering("1.1",..g)#h(.55em)]}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:s,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.25pt,spacing:5.25pt)
  page(..setup((25mm,22mm,18.88mm,14.47mm)),{
    v(20mm);cent([山西大学高等学历继续教育],n:18pt,f:hei,w:"bold")
    v(18mm);cent([毕 业 论 文],n:48pt,w:"bold")
    v(1fr)
    grid(columns:(60pt,1fr),align:left+horizon,column-gutter:4pt,
      text([题　目],size:16pt,font:hei,weight:"bold"),cent(meta.title,n:22pt,w:"bold"))
    if g("subtitle")!=""{v(8pt);cent(g("subtitle"),n:16pt,f:zh-kai)}
    v(1fr)
    gridfields((([教 学 点],p("site")),([姓　名],names.join("、")),([学　号],p("student_id")),
      ([专　业],g("major")),([指导教师],p("supervisor"))))
    v(22mm);cent(g("date"),n:16pt,f:hei,w:"bold");v(6mm)
  })
  let parts=nodes(slots.body)
  let toc=parts.any(x=>x.func()==heading) or has("abstract") or has("abstract-en")
  if toc {
    set page(..en-paper,header:align(left,text([山西大学],font:s,size:1pt)),header-ascent:24.5mm)
    v(12pt);cent([目　录],n:18pt,f:hei,w:"bold");v(15.75pt)
    context{
      let body-start=query(<sxu-cont-body>).first().location().page()
      set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:0pt)
      for it in query(heading).filter(x=>x.outlined and x.level<=2){
        let loc=it.location()
        let numbering-val=counter(page).at(loc).first()
        let code=if it.numbering==none{[]}else if it.level==1{
          [#counter(heading).at(loc).first().#h(.55em)]
        }else{numbering(it.numbering,..counter(heading).at(loc))}
        block(width:100%,breakable:false,below:5.25pt,link(loc,[
          #h((it.level - 1)*1.5em)#code#it.body#h(.35em)#box(width:1fr,repeat[.])#h(.35em)
          #text(numbering(if loc.page() < body-start{"I"}else{"1"},numbering-val),font:latin-serif)
        ]))
      }
    }
    br()
  }
  if has("abstract") or has("abstract-en"){
    set page(..en-paper,footer:fol("I",shift:-2.5mm),footer-descent:2mm)
    counter(page).update(1)
    v(15.75pt);cent(meta.title,n:22pt,f:hei,w:"bold")
    if g("subtitle")!=""{v(5pt);cent(g("subtitle"),n:16pt,f:zh-kai)}
    if has("abstract"){
      {show heading:it=>[];abtag([内容摘要])}
      v(10.5pt);abstract-row([内容摘要：],slots.abstract)
      if meta.keywords_list.len()>0{abstract-row([关键词：],meta.keywords_list.join("；"))}
    }
    if has("abstract-en"){
      if g("title_en")!=""{v(10.5pt);cent(g("title_en"),n:14pt,f:latin-serif,w:"bold")}
      if g("subtitle_en")!=""{cent(g("subtitle_en"),n:14pt,f:latin-serif)}
      {show heading:it=>[];abtag([Abstract])}
      abstract-row([Abstract: ],slots.at("abstract-en"),f:latin-serif)
      if meta.keywords_en_list.len()>0{abstract-row([Key words: ],meta.keywords_en_list.join("; "),f:latin-serif)}
    }
    br()
  }
  set page(..body-conf,footer:fol("1",shift:-(27.25mm - 7.36mm)/2,down:22.5pt),footer-descent:1pt)
  counter(page).update(1);[#metadata(none)<sxu-cont-body>];counter(heading).update(0)
  set heading(numbering:chno)
  show heading:it=>{
    let k=it.level
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    block(width:100%,sticky:true,inset:(top:15.75pt),below:15.75pt,
      align(if k==1{center}else{left},
        text(it,size:if k==1{15pt}else if k==2{14pt}else{10.5pt},font:if k==1{hei}else{zh-kai})))
  }
  set footnote(numbering:n=>if n<=20{str.from-unicode(0x245f+n)}else{[(#n)]})
  set footnote.entry(separator:line(length:30mm,stroke:.5pt))
  show footnote.entry:set text(font:zh-kai,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):f=>{
    set block(breakable:false)
    f
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:s,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:0pt)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:0pt)
  show table:t=>{
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.55pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  set math.equation(supplement:[式],number-align:right)
  slots.body
  if slots.bibliography!=none and slots.bibliography!=[]{
    br();section([参考文献],above:31.5pt,below:11pt)
    render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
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
  if has("appendix"){pagebreak(weak:true);render-appendix(slots.appendix)}
}
