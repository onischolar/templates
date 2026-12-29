#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join("、")
  let pv(k)=if blind{""}else{g(k)}
  let cw=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let tx(c,size:10.5pt,font:cw,weight:"regular")=text(c,size:size,font:font,weight:weight)
  let paper=(paper:"a4",margin:27mm)
  let pb()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set text(font:cw,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  page(paper:"a4",margin:(top:13.7mm,bottom:8.3mm,x:25mm),header:none,footer:none,{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    align(center,{
      v(13mm)
      grid(columns:(28mm,78mm),column-gutter:5mm,align:center+horizon,image("zafuLogo.jpg",width:28mm, alt: "浙江农林大学校徽"),image("zafu.png",height:18mm, alt: "浙江农林大学校名"))
      v(16mm)
      tx([本科生毕业论文（设计）],size:24pt,font:ch,weight:"bold")
      if g("graduation_year")!=""{v(13mm);tx([（#g("graduation_year") 届）],size:24pt,font:ch,weight:"bold")}
      v(13mm)
      tx([风景园林与建筑学院],size:24pt,font:ch,weight:"bold")
      v(15mm)
      let line(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(center,tx(c,size:16pt)))
      let lab(c)=tx(c,size:16pt,weight:"bold")
      grid(columns:(35mm,1fr),row-gutter:11pt,align:left+bottom,
        lab([题　　目：]),line(meta.title),lab([学生姓名：]),line(who),lab([学　　号：]),line(pv("student_id")),
        lab([专业班级：]),line(if pv("class_name")!=""{pv("class_name")}else{pv("major")}),
        lab([指导教师：]),if pv("supervisor").clusters().len()>12 or pv("supervisor_title").clusters().len()>12{line(pv("supervisor"))}else{grid(columns:(1fr,auto,1fr),align:left+bottom,line(pv("supervisor")),lab([职称：]),line(pv("supervisor_title")))},
        ..(if pv("supervisor").clusters().len()>12 or pv("supervisor_title").clusters().len()>12{(lab([职称：]),line(pv("supervisor_title")))}else{()}))
      v(1fr)
      if g("date")!=""{tx(g("date"),size:16pt,weight:"bold")}
      v(26mm)
    })
  })
  if not blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{page(paper:"a4",margin:(top:13.7mm,bottom:8.3mm,x:27mm),header:none,footer:none,{
      v(18mm);align(center,tx([本科生毕业论文（设计）诚信承诺书],size:22pt,weight:"bold"));v(18mm)
      set text(size:14pt)
      set par(first-line-indent:(amount:2em,all:true),leading:21pt,spacing:21pt)
      if has("declaration"){s("declaration")}else{
        [我谨在此承诺：本人所写的毕业论文（设计）《#meta.title》均系本人独立完成，没有抄袭行为，凡涉及其他作者的观点和材料，均作了引用注释，如出现抄袭及侵犯他人知识产权的情况，后果由本人承担。]
        v(20mm);[承诺人（签名）：]
        if g("date")!=""{v(7mm);align(center,g("date"))}
      }
    })}
  }
  let hdr=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,tx([浙江农林大学本科生毕业论文（设计）],size:9pt,weight:"bold"));v(2pt);line(length:100%,stroke:.3pt)
  })
  let footer(fmt)=context align(center,tx(counter(page).display(fmt),size:10.5pt))
  set heading(numbering:"1.1")
  show heading: h=>context{
    let d=h.depth
    let sz=(14pt,12pt,10.5pt).at(d - 1,default:10.5pt)
    let sequence=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.5em)]}
    set par(first-line-indent:0pt,leading:20pt - sz,spacing:20pt - sz,justify:false)
    block(sticky:true,width:100%,above:if d==1{10pt}else{6pt},below:if d==1{10pt}else{5pt},
      align(if d==1{center}else{left},pad(left:if d==1{0pt}else{1.8em},tx(sequence+h.body,size:sz,font:if d==1{zh-kai}else{ch},weight:if d<=2{"bold"}else{"regular"}))))
  }
  let aheading(t)={
    show heading: _=>[]
    heading(t,numbering:none)
  }
  let node(c)=if c.func()==[].func(){c.children}else{(c,)}
  if node(s("body")).any(x=>x.func()==heading and x.depth==1){
    set page(..paper,header:hdr,header-ascent:5mm,footer:none)
    align(center,tx([目录],size:16pt,font:ch,weight:"bold"));v(13pt)
    show outline.entry:set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt)
    outline(title:none,depth:3,indent:1.65em)
  }
  {
    set page(..paper,numbering:"I",header:hdr,header-ascent:5mm,footer:footer("I"))
    counter(page).update(1)
    if has("abstract"){
      aheading([摘　要])
      align(center,tx(meta.title,size:16pt,font:ch,weight:"bold"))
      if not blind{align(center,tx([#g("class_name") #who #if g("supervisor")!=""{[　指导老师：#g("supervisor")]}],size:12pt,font:zh-fangsong))}
      v(11pt)
      set text(font:zh-kai)
      [#tx([摘要：],font:ch,weight:"bold")#s("abstract")]
      if meta.keywords_list.len()>0{parbreak();[#tx([关键词：],font:ch,weight:"bold")#meta.keywords_list.join("；")]}
      pb()
    }
    if has("abstract-en"){
      aheading([ABSTRACT])
      set text(font:latin-serif,lang:"en")
      if g("title_en")!=""{align(center,tx(g("title_en"),size:16pt,font:latin-serif,weight:"bold"));v(11pt)}
      [#strong[Abstract: ]#s("abstract-en")]
      if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords: ]#meta.keywords_en_list.join(", ")]}
    }
  }
  pb()
  set page(..paper,numbering:"1",header:hdr,header-ascent:5mm,footer:footer("1"))
  counter(page).update(1)
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let start(t)={pb();heading(t,numbering:none)}
  s("body")
  if slots.bibliography not in (none,[]){
    start([参考文献]);render-bib(s("bibliography"),size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
  }
  if not blind and has("acknowledgements"){start([致　谢]);s("acknowledgements")}
  if has("appendix"){start([附录]);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
}
