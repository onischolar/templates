#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let n=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let kf=(..latin-serif,..zh-kai)
  let pp=(paper:"a4",margin:(left:40mm,right:20mm,top:30mm,bottom:20mm))
  let pb()=pagebreak(weak:true)
  let t(c,size:12pt,font:sf,b:false)=text(c,font:font,size:size,weight:if b{"bold"}else{"regular"})
  let ctr(c,size:16pt,font:hf)=align(center,t(c,size:size,font:font,b:true))
  let running=block(width:100%,stroke:(bottom:.6pt),inset:(bottom:2pt),align(center,t([杭州电子科技大学信息工程学院本科毕业论文],size:10.5pt)))
  let folio=context align(center,t([- #counter(page).display("1") -],size:10.5pt,font:latin-serif))
  let ruled(c)=block(width:100%,stroke:(bottom:.75pt),inset:(bottom:2pt),align(center,t(c,size:15pt,font:kf)))
  set document(title:meta.title,author:n)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  set page(..pp,header:none,footer:none)
  page(..pp,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    v(35pt);ctr([杭州电子科技大学信息工程学院],size:28pt)
    v(28pt);ctr([本科毕业论文],size:28pt);v(20pt)
    align(center,t([（#g("cohort") 届）],size:14pt))
    v(39pt)
    align(center,block(width:330pt,grid(columns:(75pt,1fr),column-gutter:12pt,row-gutter:35pt,align:left+bottom,
      t([题　　目],size:15pt,font:kf,b:true),ruled(meta.title),
      t([学院名称],size:15pt,font:kf,b:true),ruled(g("school")),
      t([专　　业],size:15pt,font:kf,b:true),ruled(g("major")),
      t([班　　级],size:15pt,font:kf,b:true),ruled(safe("class_name")),
      t([学　　号],size:15pt,font:kf,b:true),ruled(safe("student_id")),
      t([学生姓名],size:15pt,font:kf,b:true),ruled(n.join("、")),
      t([指导教师],size:15pt,font:kf,b:true),ruled(safe("supervisor")),
      t([完成日期],size:15pt,font:kf,b:true),ruled(if g("date")==""{[#g("cohort") 年5月]}else{g("date")}))))
  })
  let children(c)=if c in (none,[]){()}else if c.func()==[].func(){c.children}else{(c,)}
  let long=children(s("body")).any(x=>x.func()==heading and x.depth==1)
  let num(..v)={
    let c=v.pos()
    if c.len()==1{numbering("一、",c.last())}else if c.len()==2{numbering("（一）",c.last())}else if c.len()==3{numbering("1．",c.last())}else{numbering("（1）",c.last())}
  }
  set heading(numbering:num)
  if has("abstract") or has("abstract-en") or long{
    set page(..pp,header:running,footer:none,header-ascent:13%,footer-descent:45%)
    if has("abstract"){
      v(27pt);ctr([摘　要]);v(30pt);s("abstract")
      if meta.keywords_list.len()>0{v(10pt);set par(first-line-indent:0pt);[#t([关键词：],font:hf,b:true)#meta.keywords_list.join("；")]}
      pb()
    }
    if has("abstract-en"){
      v(27pt);ctr([ABSTRACT],font:latin-serif);v(30pt)
      {set text(font:latin-serif);s("abstract-en")}
      if meta.keywords_en_list.len()>0{v(10pt);set par(first-line-indent:0pt);[#t([Key words: ],font:latin-serif,b:true)#meta.keywords_en_list.join("; ")]}
      pb()
    }
    if long{
      v(27pt);ctr([目　录]);v(30pt)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:1.4em);pb()
    }
  }
  set page(..pp,header:running,footer:folio,numbering:"1",header-ascent:13%,footer-descent:45%)
  counter(page).update(1)
  let sty(h)=context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.6em)]}
    let c=q+h.body
    if h.depth==1{block(width:100%,sticky:true,above:30pt,below:41pt,ctr(c))}
    else if h.depth==2{block(sticky:true,above:10pt,below:10pt,inset:(left:2em),t(c,size:14pt,font:hf,b:true))}
    else if h.depth==3{block(sticky:true,above:10pt,below:10pt,inset:(left:2em),t(c,font:hf,b:true))}
    else{block(sticky:true,above:7pt,below:7pt,inset:(left:2em),t(c,size:12pt))}
  }
  show heading:sty
  let seq(i)=context numbering("1-1",calc.max(1,counter(heading).get().first()),i)
  show figure.where(kind:image):set figure(supplement:[图],numbering:seq)
  show figure.where(kind:table):set figure(supplement:[表],numbering:seq)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  show table.cell:set text(size:10.5pt)
  set math.equation(numbering:i=>[(#seq(i))])
  if has("introduction"){
    v(8pt)
    if false{heading([引言])}else{heading([引　言],numbering:none)}
    s("introduction");pb()
  }
  {
    show heading.where(depth:1):h=>{pb();v(39pt);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);sty(h)}
    s("body")
  }
  if has("conclusion"){pb();heading([结　论],numbering:none);s("conclusion")}
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
    pb();heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
  }
  if not meta.is_blind and has("acknowledgements"){pb();heading([致　谢],numbering:none);s("acknowledgements")}
  if has("appendix"){pb();heading([附　录],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
