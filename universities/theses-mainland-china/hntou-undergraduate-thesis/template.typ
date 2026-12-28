#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto,numbering:none)={
    if source==none {heading(level:level,numbering:numbering,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",numbering)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k,d:"")=meta.at(k,default:d)
  let fld(k)=if blind{""}else{g(k)}
  let x(k)=slots.at(k,default:[])
  let humanities=g("discipline")=="humanities"
  let face=zh-serif+latin-serif
  let ss=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:20mm),header:none,numbering:none)
  let mb()=pagebreak(weak:true)
  let rule=line(length:100%,stroke:.4pt)
  let running=align(center,rule)
  let centered(body,size,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(body,size:size,font:f,weight:w)
  })
  let allnodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(h)=h.func()==heading and h.depth==1
  let headnumber(..ns)={
    let a=ns.pos()
    let n=a.last()
    if humanities{
      if a.len()==1{numbering("一",n)}else if a.len()==2{[(#numbering("一",n))]}else if a.len()==3{numbering("1.",n)}else{numbering("(1)",n)}
    }else{numbering("1.1",..a)}
  }
  set document(title:meta.title,author:names)
  set page(..sheet,footer:none)
  set text(size:12pt,font:face,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:headnumber)
  show heading:it=>{
    let d=it.level
    let size=(16pt,15pt,14pt,14pt).at(calc.min(d,4)-1)
    let tag=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(1em)]}
    block(sticky:true,width:100%,above:.5*size,below:if d==1{size}else{.5*size},{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      align(if d==1{center}else{left},text([#tag#it.body],size:size,font:ss,weight:"bold"))
    })
  }
  let pp=figure.where(kind:image)
  let tt=figure.where(kind:table)
  show pp:set figure(supplement:[图])
  show tt:set figure(supplement:[表])
  show tt:set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show table:set text(size:10.5pt,font:face)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show tt:f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(a=>a.func()==table.hline){
        table(columns:t.columns,align:t.align,stroke:none,inset:(x:3pt,y:4pt),
          table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.7pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt,font:face)
  let cohort=g("cohort",d:"2027")
  centered([海南热带海洋学院],42pt,f:ss,w:"bold")
  v(20pt)
  centered([Hainan Tropical Ocean University],22pt,f:latin-serif)
  v(74pt)
  centered([#cohort 届本科毕业论文（设计）],22pt,f:ss,w:"bold")
  v(61pt)
  centered(meta.title,18pt,f:ss,w:"bold")
  v(54pt)
  let coverrow(l,r)=(text(l,font:zh-fangsong,weight:"bold"),block(width:100%,stroke:(bottom:.35pt),inset:(bottom:2pt),text(r,font:zh-fangsong,weight:"bold")))
  align(center,block(width:74%,{
    set text(size:16pt)
    set par(first-line-indent:0pt)
    grid(columns:(86pt,1fr),row-gutter:16pt,
      ..(coverrow([学　　院：],fld("school")),coverrow([专　　业：],fld("major")),
      coverrow([姓　　名：],names.join("、")),coverrow([班　　级：],fld("student_class")),
      coverrow([学　　号：],fld("student_id")),coverrow([指导教师：],[#fld("advisor") #if fld("advisor_title")!=""{[(#fld("advisor_title"))]}]),
      ..(if fld("second_advisor")!=""{(coverrow([], [#fld("second_advisor") #if fld("second_title")!=""{[(#fld("second_title"))]}]),)}else{()}),
      coverrow([评定成绩：],fld("grade"))).flatten())
  }))
  let annexes=(
    ("task", [二、毕业论文（设计）课题任务书]),
    ("proposal", [三、毕业论文（设计）开题报告]),
    ("interim", [四、毕业论文（设计）中期报告]),
    ("similarity", [五、毕业论文（设计）查重报告]),
    ("supervision", [六、毕业论文（设计）指导教师审阅表]),
    ("review", [七、毕业论文（设计）评阅教师评阅表]),
    ("defense", [八、毕业论文（设计）答辩评审表]),
  )
  let attachment(a)=fld(a.at(0)+"_pdf")
  let pagecount(a)=calc.max(1,g(a.at(0)+"_pages",d:1))
  let available=annexes.filter(a=>attachment(a)!="")
  mb()
  if allnodes(slots.body).any(root) or available.len()>0{
    v(14pt)
    centered([目　录],22pt,f:ss,w:"bold")
    v(73pt)
    centered(if humanities{[第一部分　毕业论文（或设计说明书）]}else{[第一部分　设计说明书（或毕业论文）]},18pt,f:ss)
    v(47pt)
    align(center,block(width:88%,{
      set text(size:14pt)
      set par(first-line-indent:0pt)
      [#if humanities{[一、毕业论文（或设计说明书）]}else{[一、设计说明书（或毕业论文）]} #box(width:1fr,repeat[.]) #context link(<paper-open>)[1–#counter(page).at(locate(<paper-close>)).first()]]
      v(83pt)
      centered([第二部分　过程管理资料],18pt,f:ss)
      v(45pt)
      for a in available{
        block(below:17pt,[#a.at(1) #box(width:1fr,repeat[.]) #context link(label(a.at(0)))[#{let n=counter(page).at(locate(label(a.at(0)))).first(); if pagecount(a)==1{str(n)}else{[ #n–#(n+pagecount(a)-1)]}}]])
      }
    }))
    mb()
  }
  v(97pt)
  centered([#cohort 届本科生#if humanities{[毕业设计论文（说明书）]}else{[毕业设计说明书（论文）]}],22pt,f:ss,w:"bold")
  v(60pt)
  centered(meta.title,22pt,f:ss,w:"bold")
  v(55pt)
  align(center,block(width:79%,{
    set text(size:15pt,weight:"bold")
    set par(first-line-indent:0pt)
    grid(columns:(122pt,78pt,1fr),inset:(x:5pt,y:6.4pt),
      [学　　　院：],grid.cell(colspan:2,fld("school")),
      [专　　　业：],grid.cell(colspan:2,fld("major")),
      [学 生 姓 名：],grid.cell(colspan:2,names.join("、")),
      [班　　　级：],fld("student_class"),[学号 #fld("student_id")],
      [指导教师姓名：],fld("advisor"),[职称 #fld("advisor_title")],
      ..(if fld("second_advisor")!=""{([],fld("second_advisor"),[职称 #fld("second_title")])}else{()}),
      [提 交 日 期：],grid.cell(colspan:2,if fld("date")==""{[年　月　日]}else{fld("date")}),
    )
  }))
  v(1fr)
  centered(if fld("date")==""{[年　月]}else{fld("date")},15pt)
  mb()
  set page(..sheet,header:running,header-ascent:20%,footer:none)
  for lng in ("abstract","abstract-en"){
    if lng in slots{
      let eng=lng=="abstract-en"
      v(14pt)
      centered(if eng{g("title_en",d:meta.title)}else{meta.title},18pt,f:if eng{latin-serif}else{ss},w:"bold")
      v(76pt)
      centered(if eng{[ABSTRACT]}else{[摘　要]},15pt,f:if eng{latin-serif}else{ss},w:if eng{"bold"}else{"regular"})
      v(18pt)
      x(lng)
      v(20pt)
      {
        set par(first-line-indent:0pt)
        let keys=if eng{meta.keywords_en_list}else{meta.keywords_list}
        if keys.len()>0{[#text(if eng{[Keywords: ]}else{[关键词：]},font:if eng{latin-serif}else{ss},weight:"bold")#text(keys.join(if eng{", "}else{"，"}),font:if eng{latin-serif}else{ss})]}
      }
      mb()
    }
  }
  if allnodes(slots.body).any(root){
    v(10pt)
    centered([目　录],16pt,f:ss,w:"bold")
    v(24pt)
    show outline.entry: it=>text(it,font:if it.level==1{ss}else{face},size:if it.level==1{14pt}else{12pt})
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    outline(title:none,depth:3,indent:d=>if d==1{0pt}else if d==2{24pt}else{40pt})
  }
  mb()
  set page(..sheet,header:running,header-ascent:20%,footer:context align(center,text(counter(page).display("1"),size:9pt,font:latin-serif)),footer-descent:23pt)
  counter(page).update(1)
  [#metadata(none) <paper-open>]
  let reset()={counter(pp).update(0);counter(tt).update(0);counter(math.equation).update(0)}
  let chapter=0
  for n in allnodes(slots.body){
    if root(n){if chapter>0{mb()};chapter+=1;reset();n}
    else{
      let ch=calc.max(1,chapter)
      set figure(numbering:i=>numbering("1.1",ch,i))
      set math.equation(numbering:i=>[（#(ch).#i）],number-align:right)
      n
    }
  }
  let tail(t)= {mb(); heading(t,numbering:none)}
  if "conclusion" in slots{let section-content=x("conclusion")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      mb();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    } else { tail([结论]);x("conclusion") }}
  if slots.bibliography not in (none,[]){tail([参考文献]);render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)}
  if "appendix" in slots{
    let i=0
    let nodes=allnodes(x("appendix"))
    if not nodes.any(root){i+=1;tail([附录 A]);counter(heading).update(1)}
    for a in nodes{
      if root(a){i+=1;mb();counter(heading).update(i - 1);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);rehead(a,a.body,numbering:n=>[附录 #numbering("A",n)]);counter(heading).update((i,0))}
      else{set heading(numbering:"A.1");set figure(numbering:n=>numbering("A1",calc.max(i,1),n));set math.equation(numbering:n=>[(#numbering("A1",calc.max(i,1),n))]);a}
    }
  }
  if not blind and "acknowledgements" in slots{
    tail([致谢]); x("acknowledgements")
    v(26pt)
    align(right,[学生签名：　　　　　　 \ 日　　期：　　　　　　])
  }
  [#metadata(none) <paper-close>]
  for a in available{
    mb()
    let k=a.at(0)
    [#metadata(none) #label(k)]
    oni-embed-pdf-pages(attachment(a),pages:range(1,pagecount(a)+1))
  }
}
