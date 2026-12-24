#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let names=if b{()}else{meta.authors.map(x=>x.name)}
  let text-face=(..latin-serif,..zh-serif)
  let zh-strong=latin-serif.slice(0,-2)+zh-sans
  let has(k)=slots.at(k,default:[])!=[]
  let br()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let sheet=(paper:"a4",margin:(left:77.25pt,right:20.85pt,top:54.95pt,bottom:77.9pt),header:none,numbering:none)
  let cover=(paper:"a4",margin:(top:47mm,bottom:27mm,left:29mm,right:29mm),header:none,footer:none,numbering:none)
  let centerline(c,n:16pt,f:latin-serif,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:n/2,spacing:n/2)
    text(c,font:f,size:n,weight:w)
  }))
  let field(k,c)=(
    text(k,font:zh-strong,size:16pt,weight:"bold"),
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),text(c,font:text-face,size:16pt)),
  )
  let mark(c)={show heading:it=>box(width:0pt,height:0pt,[]);heading(c,numbering:none)}
  let fol(f)=context align(right,text(font:latin-serif,size:10.5pt,counter(page).display(f)))
  let han=if g("title_zh")!=""{g("title_zh")}else{meta.title}
  let translation=g("headings_zh").split("\n")
  let fmt-number(..ns)={
    let r=ns.pos()
    if r.len()==1{numbering("1.",r.first())}else{numbering("1.1",..r)}
  }
  let heads=nodes(slots.body).filter(c=>c.func()==heading)
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:text-face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.25pt,spacing:5.25pt)
  page(..cover,{
    set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
    centerline([山西大学高等教育自学考试],n:18pt,f:zh-strong)
    v(17mm);centerline([毕 业 论 文],n:48pt,f:text-face);v(25mm)
    grid(columns:(65pt,1fr),column-gutter:8pt,row-gutter:17pt,align:left+horizon,
      ..field([题　目],block({
        text(han,font:zh-strong,size:16pt,weight:"bold")
        if g("subtitle")!=""{linebreak();text(g("subtitle"),font:text-face,size:15pt)}
      })),
      ..field([专　业],if g("major")==""{[英语]}else{g("major")}),
      ..field([姓　名],names.join("、")),..field([准考证号],p("exam_id")),
      ..field([指导教师],p("supervisor")))
    v(1fr)
    if g("date")!=""{centerline(g("date"),n:16pt,f:zh-strong)}
  })
  let left-para(t,c,f:text-face)=block({
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    [#text(t,font:f,weight:"bold")#h(.4em)#text(c,font:text-face)]
  })
  if has("abstract") or has("abstract-zh"){
    set page(..sheet,footer:fol("I"),footer-descent:8pt)
    counter(page).update(1)
    if has("abstract"){
      set text(lang:"en")
      v(15.75pt);centerline(meta.title,n:14pt)
      if g("subtitle")!=""{centerline(g("subtitle"),n:15pt,w:"regular")}
      v(15.75pt);mark([Abstract]);left-para([Abstract],slots.abstract)
      if meta.keywords_list.len()>0{v(15.75pt);left-para([Key Words:],meta.keywords_list.join("; "))}
      br()
    }
    if has("abstract-zh"){
      set text(lang:"zh")
      v(15.75pt);centerline(han,n:16pt,f:zh-strong)
      v(15.75pt);mark([摘要]);left-para([摘　　要],slots.at("abstract-zh"),f:zh-strong)
      if g("keywords_zh")!=""{
        v(15.75pt);left-para([关键词：],g("keywords_zh"),f:zh-strong)
      }
      br()
    }
  }
  let contents(chinese:false)=context{
    let start=query(<sxu-self-en-body>).first().location().page()
    let items=query(heading).filter(h=>h.outlined and h.level<=3)
    let n=0
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    for it in items{
      let loc=it.location()
      let num=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(loc))#h(.8em)]}
      let name=if it.numbering!=none{
        let trans=translation.at(n,default:"")
        n+=1
        if chinese and trans!=""{trans}else{it.body}
      }else if chinese{
        if it.body==[Abstract]{[英文摘要]}
        else if it.body==[Bibliography]{[参考文献]}
        else if it.body==[Acknowledgements]{[致谢]}
        else if it.body==[Appendix]{[附录]}
        else{it.body}
      }else if it.body==[摘要]{[Chinese Abstract]}else{it.body}
      let npage=numbering(if loc.page() < start{"I"}else{"1"},counter(page).at(loc).first())
      link(loc,pad(left:(it.level - 1)*2em,par([
        #text([#num#name],weight:if chinese{"regular"}else{"bold"})
        #h(.35em)#box(width:1fr,repeat[.])#h(.35em)
        #text(npage,font:latin-serif)
      ])))
    }
  }
  if heads.len()>0 or has("abstract") or has("abstract-zh"){
    set page(..sheet,footer:none)
    centerline([目　录],n:16pt,f:zh-strong);v(15.75pt);contents(chinese:true);br()
    centerline([Contents],n:16pt);v(15.75pt);contents();br()
  }
  set page(..sheet,footer:fol("1"),footer-descent:8pt)
  counter(page).update(1)
  [#metadata(none)<sxu-self-en-body>]
  counter(heading).update(0)
  set heading(numbering:fmt-number)
  show heading:it=>context{
    if it.numbering==none{it}
    else{
      let d=it.level
      let n=if d==1{14pt}else if d==2{12pt}else{10.5pt}
      let gap=(.8,.5,.3).at(d - 1,default:.3)*(1.5*n)
      let pre=[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.8em)]
      set text(font:zh-strong,size:n,weight:"bold")
      set par(first-line-indent:0pt,leading:n/2,spacing:n/2,justify:false)
      block(width:100%,sticky:true,inset:(top:gap),below:5.25pt,[#pre#it.body])
    }
  }
  set footnote.entry(separator:line(length:28mm,stroke:.5pt))
  show footnote.entry:set text(font:text-face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(number-align:right)
  let seen=false
  for it in nodes(slots.body){
    if seen and it.func()==heading and it.depth==1{br()}
    if it.func()!=metadata{seen=true}
    it
  }
  if slots.at("bibliography",default:none) not in (none,[]){
    br()
    mark([Bibliography])
    block(sticky:true,below:0pt,text([Bibliography:],font:latin-serif,size:14pt,weight:"bold"))
    let items=slots.bib_entries
    let grouped=items.filter(e=>e.lang=="en")+items.filter(e=>e.lang not in ("en","zh"))+items.filter(e=>e.lang=="zh")
    let labeled=grouped.enumerate().map(((i,e))=>e+(label:[\[#(i + 1)\]],))
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
    set block(spacing:5.25pt)
    slots.at("bib_manual", default: none)
    for e in labeled{
      let item=par(e.body)
      let target=e.at("target",default:none)
      grid(columns:(auto,1fr),column-gutter:0pt,e.label,
        if target==none{item}else{[#item#label(target)]})
    }
  }
  if has("appendix"){
    br();mark([Appendix]);centerline([Appendix]);v(10.5pt)
    for it in nodes(slots.appendix){
      if it.func()==heading{
        let h=heading(it.body,level:calc.max(2,it.depth),numbering:none,outlined:false)
        let lab=it.at("label",default:none)
        if lab==none{h}else{[#h#lab]}
      }else{it}
    }
  }
  if not b and has("acknowledgements"){
    br();mark([Acknowledgements]);v(31.5pt);centerline([Acknowledgements],n:16pt)
    v(15.75pt);slots.acknowledgements
  }
}
