#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join("、")
  let safe(k)=if blind{""}else{g(k)}
  let cf=(..latin-serif,..zh-fangsong)
  let paper=(paper:"a4",margin:(x:31.75mm,y:25.4mm))
  let pb()=pagebreak(weak:true)
  let tx(c,size:12pt,w:"regular")=text(c,size:size,font:cf,weight:w)
  let title(c)=align(center,tx(c,size:16pt,w:"bold"))
  let field(c)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),align(center,tx(c,size:16pt)))
  let hdr=context{
    let odd=calc.rem(here().page(),2)==1
    let n=if odd{meta.title}else{[浙江大学本科生毕业论文（设计）]}
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(if odd{right}else{left},tx(n,size:9pt))
  }
  let folio(n)=context align(center,text(counter(page).display(n),size:10.5pt,font:latin-serif))
  set document(title:meta.title,author:names)
  set text(font:cf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  page(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm),header:none,footer:none,{
    set par(first-line-indent:0pt,leading:10pt,spacing:10pt,justify:false)
    v(14mm);align(center,image("wordmark.jpg",width:108mm));v(10mm)
    align(center,tx([本 科 生 毕 业 论 文（设计）],size:24pt,w:"bold"));v(12mm)
    align(center,tx([文献综述和开题报告],size:24pt,w:"bold"));v(11mm)
    align(center,image("crest.jpg",width:30mm,height:30mm,fit:"stretch"));v(29mm)
    align(center,block(width:116mm,grid(columns:(33mm,1fr),column-gutter:4mm,row-gutter:28pt,align:left+bottom,
      tx([姓名与学号],size:16pt),field((who,safe("student_id")).filter(x=>x!="").join("　")),
      tx([指导教师],size:16pt),field(safe("supervisor")),tx([年级与专业],size:16pt),field(g("year_major")),tx([所在学院],size:16pt),field([材料科学与工程学院])
    )))
  })
  let hd(c)=if c.func()==[].func(){c.children}else{(c,)}
  if has("literature-review") or has("proposal") or hd(s("body")).any(x=>x.func()==heading and x.depth==1){
    pagebreak(to:"odd")
    set page(..paper,header:hdr,header-ascent:3mm,numbering:"I",footer:folio("I"),footer-descent:8mm)
    counter(page).update(1)
    v(24pt);title([目　录]);v(18pt)
    show outline.entry:it=>{
      let d=it.element.depth
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
      set text(size:12pt,font:cf,weight:if d==1{"bold"}else{"regular"})
      pad(top:if d==1{12pt}else{6pt},it)
    }
    outline(title:none,depth:4,indent:1em)
  }
  pagebreak(to:"odd")
  set page(..paper,header:hdr,header-ascent:3mm,numbering:"1",footer:folio("1"),footer-descent:8mm)
  counter(page).update(1)
  show heading:h=>context{
    let d=h.depth
    let t=counter(heading).at(h.location())
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..t)#box(width:1em)]}
    let sz=(16pt,16pt,15pt,14pt).at(d - 1,default:14pt)
    set par(first-line-indent:0pt,leading:sz*.5+5pt,spacing:sz*.5+5pt,justify:false)
    block(sticky:true,width:100%,above:if d<=2{24pt}else{12pt},below:if d==1{18pt}else{6pt},
      align(if d==1{center}else{left},tx(n+h.body,size:sz,w:"bold")))
  }
  let fmt(n)=context{
    numbering("1.1",calc.max(counter("portfolio-part").get().first(),1),n)
  }
  let section(t,c,part:1,new:false)={
    if new{pagebreak(to:"odd")}
    heading(t,numbering:none)
    counter("portfolio-part").update(part)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    counter(heading).update((0,))
    set heading(offset:1,numbering:(first,..tail)=>{
      let xs=tail.pos()
      if xs.len()==0{numbering("1.",first)}
      else if xs.len()==1{numbering("1.",xs.first())}
      else{numbering("1.1",..xs)}
    })
    c
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:fmt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fmt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:cf,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set math.equation(numbering:n=>[(#fmt(n))])
  let review=has("literature-review")
  if review{section([一、文献综述],s("literature-review"))}
  section([二、开题报告],(if has("proposal"){s("proposal")}else{[]})+s("body"),part:2,new:review)
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
    pb();heading([参考文献],numbering:none)
    render-bib(s("bibliography"),size:10.5pt,leading:10pt,entry-spacing:10pt)
  }
  if has("translation"){
    section([三、外文翻译],{
      if g("translation_title")!=""{title(g("translation_title"));v(11pt)}
      s("translation")
    },part:3,new:true)
  }
  if has("foreign-original"){section([四、外文原文],s("foreign-original"),part:4,new:true)}
  if has("appendix"){pb();heading([附录],numbering:none);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
  if not blind{
    for k in ("task_pdf","requirements_pdf","assessment_pdf","defense_pdf"){
      if g(k)!=""{oni-embed-pdf-pages(g(k),pages:(1,))}
    }
  }
}
