#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors.map(p=>p.name)}
  let author=if people.len()==0{""}else{people.join("、")}
  let serif=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(top:25mm,bottom:20mm,inside:45mm,outside:20mm))
  let flat=(paper:"a4",margin:(top:25mm,bottom:20mm,left:37mm,right:37mm))
  let new()=pagebreak(weak:true)
  let leaf(c)=page(..flat,header:none,footer:none,numbering:none,c)
  let center-text(c,n:18pt,face:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    text(c,font:face,size:n,weight:w)
  })
  let table-field(x)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),center-text(x,n:14pt,face:serif,w:"regular"))
  let fields(rows)=context{
    let w=if rows.any(((k,v))=>measure(text(v,font:serif,size:14pt)).width>43mm){90mm}else{43mm}
    align(center,grid(columns:(23mm,w),column-gutter:2mm,row-gutter:12pt,align:left+horizon,
      ..rows.map(((k,v))=>(text(k,font:zh-kai,size:14pt),table-field(v))).flatten()))
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  leaf({
    grid(columns:(1fr,auto),image("emblem.png",width:33mm),
      if g("cover_score")!="" and not blind{text([成绩 #g("cover_score")],font:zh-kai,size:14pt)})
    v(6pt);align(center,image("wordmark.png",width:83mm));v(6pt)
    center-text([本科毕业论文（设计）],n:23pt,face:zh-kai)
    v(14pt)
    align(center,grid(columns:(16mm,102mm),rows:(auto,auto),align:left+horizon,row-gutter:10pt,
      text([题目：],font:zh-kai,size:14pt),
      block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),center-text(meta.title,n:22pt)),
      [],block(width:100%,height:9mm,stroke:(bottom:.5pt))))
    v(18pt)
    fields((..if blind{()}else{(("学生姓名",author),("学　　号",g("student_id")),("指导教师",g("advisor")))},
      ("院　　系",g("department")),("专　　业",g("major")),("年　　级",g("year_group"))))
    v(.8fr);center-text([教务处制],n:14pt,face:zh-kai)
    v(11pt);center-text(if g("submission_month")==""{[年　月]}else{g("submission_month")},n:14pt,face:zh-kai,w:"regular")
    v(.65fr)
  })
  if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
  else if not blind{leaf({
    v(23pt);center-text([诚信声明],n:16pt);v(28pt)
    set text(size:14pt)
    set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt)
    [本人郑重声明：本人所呈交的毕业论文（设计），是在导师的指导下独立进行研究所取得的成果。毕业论文（设计）中凡引用他人已经发表或未发表的成果、数据、观点等，均已明确注明出处。除文中已经注明引用的内容外，不包含任何其他个人或集体已经发表或在网上发表的论文。]
    par([特此声明。]);v(25pt)
    align(right,block(width:83mm,{
      set par(first-line-indent:0pt,leading:12pt,justify:false)
      [论文作者签名：];v(10pt);[日　期：　　　年　　月　　日]
    }))
  })}
  let folio(loc)={
    let f=query(<nwu-front>).at(0,default:none)
    if f!=none and loc.page()>=f.location().page(){str(loc.page() - f.location().page() + 1)}else{""}
  }
  let footer=context {
    let pn=folio(here())
    if pn!=""{
      set text(font:latin-serif,size:10.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
      let shift=if calc.rem(here().page(),2)==1{-12.5mm}else{12.5mm}
      align(center,move(dx:shift,pn))
    }
  }
  set page(..sheet,header:none,footer:footer,footer-descent:5mm,numbering:none)
  [#metadata(none)<nwu-front>]
  let hn(..p)={
    let a=p.pos();let n=a.len();let k=a.last()
    if n<=3{numbering("1.1",..a)}
    else if n==4{str(k)}else if n==5{[（#k）]}else{numbering("①",k)}
  }
  set heading(numbering:hn)
  show heading:it=>{
    let n=it.level
    set text(font:sans,size:(18pt,14pt,12pt).at(n - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    block(width:100%,sticky:true,above:if n==1{0pt}else{24pt - (18pt,14pt,12pt).at(n - 1,default:12pt)},below:if n==1{6pt}else{12pt},{
      [#metadata(it.location())<nwu-dst>]
      align(if n==1{center}else{left},it)
    })
  }
  let section(t,c,listed:true)={
    new();heading(t,numbering:none,outlined:listed);c
  }
  let front-heading(t,eng:false)={
    show heading:it=>block(width:100%,sticky:true,{
      [#metadata(it.location())<nwu-dst>]
      center-text(t,n:18pt,face:if eng{latin-serif}else{sans})
    })
    heading(t,numbering:none,outlined:false)
  }
  let abstract(body,keys,eng:false)={
    new()
    let ft=if eng{latin-serif}else{sans}
    front-heading(if eng{[ABSTRACT]}else{[摘要]},eng:eng);v(10pt)
    set text(font:if eng{latin-serif}else{serif},lang:if eng{"en"}else{"zh"})
    body
    if keys.len()>0{v(6pt);block({
      set par(first-line-indent:0pt)
      text(if eng{[Keywords: ]}else{[关键词：]},font:ft,size:12pt,weight:"bold")
      keys.join(if eng{", "}else{"，"})
    })}
  }
  if "abstract" in slots{abstract(slots.abstract,meta.keywords_list)}
  if "abstract-en" in slots{abstract(slots.at("abstract-en"),meta.keywords_en_list,eng:true)}
  new()
  center-text([目录]);v(9pt)
  show outline.entry:it=>context {
    let t=it.element.location();let a=query(<nwu-dst>).find(m=>m.value==t)
    let loc=if a==none{t}else{a.location()}
    let n=it.level;let p=it.prefix()
    set text(font:if n==1{sans}else{serif},size:if n==1{14pt}else{12pt},weight:if n==1{"bold"}else{"regular"})
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt,justify:false)
    link(loc,block(width:100%,inset:(left:(n - 1)*12pt),[
      #if p!=none{[#text(p,font:latin-serif)#h(.6em)]}#it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
      #text(folio(loc),font:latin-serif,size:12pt,weight:"regular")
    ]))
  }
  outline(title:none,depth:3)
  new()
  counter(heading).update(0)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):it=>{show figure.caption:set text(font:sans,size:12pt,weight:"bold");it}
  show figure.where(kind:table):a=>context{
    let token=("nwu-table-start",a.location())
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and a.numbering!=none{center-text([表 #numbering(a.numbering,..counter(figure.where(kind:table)).at(a.location()))（续）],n:10.5pt);v(4pt)}
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.3pt),..h.children,table.hline(stroke:.7pt)),
          ..t.children.slice(1),table.hline(stroke:1.3pt))
      }else{t}
    }
    if a.caption==none{a}else{block(width:100%,sticky:true,below:a.gap,{metadata(token);align(center,a.caption)});set align(center);show block:set block(breakable:true);a.body}
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:1pt))
  show table:set text(font:serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show super:set text(size:12pt)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:64mm,stroke:1pt))
  show footnote.entry:set text(font:serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:0pt)
  show footnote.entry:set block(breakable:false)
  set math.equation(supplement:[式],number-align:right)
  let list(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let render-body(parts, appendix:false)={
    let n=0
    let k=if appendix{parts.position(chapter)}else{none}
    let prefix=if k!=none and k>0{parts.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    for x in (if k!=none{parts.slice(k)}else{parts}){
      if chapter(x){
        new();reset();n+=1
        if appendix{
          let letter=numbering("A",n)
          let title=if x.body==[]{[附录 #letter]}else{[附录 #letter　#x.body]}
          let h=heading(title,numbering:none)
          let id=x.at("label",default:none)
          if id==none{h}else{[#h#id]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:i=>[A#i]);set math.equation(numbering:i=>[(A#i)]);q}}
        }else{x}
      }else{
        let k=calc.max(1,n)
        set heading(numbering:if appendix{(..v)=>{
          let a=v.pos()
          if a.len()>1{[附 #numbering("A",k)#numbering("1.1",..a.slice(1))]}else{none}
        }}else{hn})
        let fig(i)=if appendix{[ #numbering("A",k)#i ]}else{numbering("1.1",k,i)}
        set figure(numbering:fig)
        set math.equation(numbering:i=>[(#fig(i))])
        x
      }
    }
  }
  render-body(list(slots.body))
  if "conclusion" in slots{section([结论],slots.conclusion)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:12pt,entry-spacing:0pt,hanging-indent:8mm))
  }
  if "appendix" in slots{
    let xs=list(slots.appendix)
    render-body(if xs.any(chapter){xs}else{(heading(depth:1,[]),)+xs},appendix:true)
  }
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements,listed:false)}
  if not blind and g("archive_pdf")!=""{oni-embed-pdf-pages(g("archive_pdf"))}
}
