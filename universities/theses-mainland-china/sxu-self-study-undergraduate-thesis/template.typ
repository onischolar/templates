#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default, render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let has(k)=slots.at(k,default:[])!=[]
  let br()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let sheet=(paper:"a4",margin:(left:77.25pt,right:20.85pt,top:54.95pt,bottom:77.9pt),header:none,numbering:none)
  let cover=(paper:"a4",margin:(top:47mm,bottom:27mm,left:29mm,right:29mm),header:none,footer:none,numbering:none)
  let title(c,n:15pt,f:black,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:n/2,spacing:n/2)
    text(c,font:f,size:n,weight:w)
  }))
  let field(k,c)=(
    text(k,font:black,size:16pt,weight:"bold"),
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),text(c,font:face,size:16pt)),
  )
  let mark(c)={show heading:it=>box(width:0pt,height:0pt,[]);heading(c,numbering:none)}
  let fol(f)=context align(right,text(font:latin-serif,size:10.5pt,counter(page).display(f)))
  let sec(c,above:15.75pt,below:15.75pt)=block(width:100%,above:above,below:below,sticky:true,{
    mark(c);title(c)
  })
  let hn(..n)=numbering("1.1",..n.pos())
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.25pt,spacing:5.25pt)
  page(..cover,{
    set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
    title([山西大学高等教育自学考试],n:18pt)
    v(17mm)
    title([毕 业 论 文],n:48pt,f:face)
    v(25mm)
    grid(columns:(65pt,1fr),column-gutter:8pt,row-gutter:17pt,align:left+horizon,
      ..field([题　目],meta.title),
      ..field([专　业],g("major")),
      ..field([姓　名],names.join("、")),
      ..field([准考证号],p("exam_id")),
      ..field([指导教师],p("supervisor")))
    v(1fr)
    if g("date")!=""{title(g("date"),n:16pt)}
  })
  let h1=nodes(slots.body).any(it=>it.func()==heading)
  let abs=has("abstract") or has("abstract-en")
  if h1 or abs{
    set page(..sheet,footer:none)
    title([目　录],n:18pt);v(15.75pt)
    context{
      let body=query(<sxu-self-body>).first().location().page()
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
      for it in query(heading).filter(it=>it.outlined and it.level<=2){
        let loc=it.location()
        let pre=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(loc))#h(.75em)]}
        link(loc,pad(left:(it.level - 1)*2em,par([#pre#it.body#h(.35em)#box(width:1fr,repeat[.])#h(.35em)
          #text(font:latin-serif,numbering(if loc.page() < body{"I"}else{"1"},counter(page).at(loc).first()))])))
      }
    }
    br()
  }
  let ar(label,content,f:zh-kai,lf:black,n:10.5pt)=block({
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    [#text(label,font:lf,size:n,weight:"bold")#h(1em)#text(content,font:f)]
  })
  if abs{
    set page(..sheet,footer:fol("I"),footer-descent:8pt)
    counter(page).update(1)
    v(15.75pt);title(meta.title,n:22pt)
    if g("subtitle")!=""{v(8pt);title(g("subtitle"),n:16pt,f:zh-kai,w:"regular")}
    v(15.75pt)
    if has("abstract"){
      mark([摘要]);ar([摘要],slots.abstract)
      if meta.keywords_list.len()>0{ar([关键词],meta.keywords_list.join("；"))}
    }
    if has("abstract-en"){
      v(15.75pt)
      mark([Abstract]);ar([Abstract:],slots.at("abstract-en"),f:latin-serif,lf:latin-serif,n:14pt)
      if meta.keywords_en_list.len()>0{ar([Key words],meta.keywords_en_list.join("; "),f:latin-serif,lf:latin-serif)}
    }
    br()
  }
  set page(..sheet,footer:fol("1"),footer-descent:8pt)
  counter(page).update(1)
  [#metadata(none)<sxu-self-body>]
  counter(heading).update(0)
  set heading(numbering:hn)
  show heading:it=>context{
    if it.numbering==none{it}
    else{
      let d=it.level
      let n=if d==1{15pt}else if d==2{14pt}else{10.5pt}
      let gap=n*1.5
      let pre=[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]
      set text(font:if d==1{black}else{zh-kai},size:n,weight:if d==1{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:n/2,spacing:n/2,justify:false)
      block(width:100%,sticky:true,above:gap,below:gap,
        align(if d==1{center}else{left},[#pre#it.body]))
    }
  }
  set footnote(numbering:"[1]")
  set footnote.entry(separator:line(length:28mm,stroke:.5pt))
  show footnote.entry:set text(font:zh-kai,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(supplement:[式],number-align:right)
  v(15.75pt)
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    sec([参考文献],above:31.5pt,below:11pt)
    let ordered=slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))
    let grouped=ordered.filter(e=>e.lang=="zh")+ordered.filter(e=>e.lang!="zh")
    let labeled=if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{grouped.enumerate().map(((i,e))=>e+(label:[\[#(i + 1)\]],))}
    render-bib(({render-bib((slots.at("bib_manual", default: none)), leading:5.25pt, entry-spacing:5.25pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:labeled,leading:5.25pt,entry-spacing:5.25pt)}}))
  }
  if has("appendix"){
    br();sec([附录])
    for it in nodes(slots.appendix){
      if it.func()==heading{
        let h=heading(it.body,level:calc.max(2,it.depth),numbering:none,outlined:false)
        let lab=it.at("label",default:none)
        if lab==none{h}else{[#h#lab]}
      }else{it}
    }
  }
  if not blind and has("acknowledgements"){br();sec([致谢]);slots.acknowledgements}
}
