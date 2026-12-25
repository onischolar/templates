#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let fld(k)=if blind{""}else{g(k)}
  let x(k)=slots.at(k,default:[])
  let zhtitle=g("title_zh",d:meta.title)
  let entitle=g("title_en",d:meta.title)
  let face=zh-serif+latin-serif
  let ss=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:20mm),header:none,numbering:none)
  let mb()=pagebreak(weak:true)
  let rule=line(length:91%,stroke:.75pt)
  let running=align(center,rule)
  let centered(body,size,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(body,size:size,font:f,weight:w)
  })
  let allnodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(h)=h.func()==heading and h.depth==1
  let headnumber(..ns)={
    numbering("1.1",..ns.pos())
  }
  set document(title:meta.title,author:names)
  set page(..sheet,header:align(left,line(length:100%,stroke:.75pt)),header-ascent:1%,footer:none)
  set text(size:12pt,font:face,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  set heading(numbering:headnumber)
  show heading:it=>{
    let d=it.level
    let size=(16pt,15pt,14pt,12pt).at(calc.min(d,4)-1)
    let tag=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(1em)]}
    block(sticky:true,width:100%,above:.5*size,below:if d==1{size}else{.5*size},{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      align(if d==1{center}else{left},text([#tag#it.body],size:size,font:latin-serif,weight:"bold"))
    })
  }
  let pp=figure.where(kind:image)
  let tt=figure.where(kind:table)
  show pp:set figure(supplement:[Figure])
  show tt:set figure(supplement:[Table])
  show tt:set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show table:set text(size:10.5pt,font:face)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show tt:f=>{
    let t=allnodes(f.body).first(default:none)
    if t!=none and t.func()==table{
      let h=t.children.first(default:none)
      if h!=none and h.func()==table.header and not t.children.any(a=>a.func()==table.hline){
        let n=t.columns.len()
        let rows=calc.ceil(t.children.slice(1).map(c=>if c.func()==table.cell{c.at("colspan",default:1)}else{1}).sum(default:0)/n)
        set table(inset:(x:3pt,y:4pt),stroke:(_,y)=>(top:if y==0{1pt},bottom:if y==0{.7pt}else if y==rows{1pt}))
        f
      }else{f}
    }else{f}
  }
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt,font:face)
  show footnote.entry:it=>pad(bottom:12pt,it)
  let cohort=g("cohort",d:"2027")
  v(12pt)
  centered([海南热带海洋学院],42pt,f:ss,w:"bold")
  v(20pt)
  centered([Hainan Tropical Ocean University],22pt,f:latin-serif)
  v(74pt)
  centered([#cohort 届本科毕业论文（设计）],22pt,f:ss,w:"bold")
  v(61pt)
  centered(zhtitle,18pt,f:ss,w:"bold")
  v(2fr)
  let coverrow(l,r)=(text(l,font:zh-fangsong,weight:"bold"),block(width:100%,stroke:(bottom:.35pt),inset:(bottom:2pt),text(r,font:zh-fangsong,weight:"bold")))
  pad(left:62pt,right:16pt,block(width:100%,{
    set text(size:16pt)
    set par(first-line-indent:0pt)
    grid(columns:(86pt,1fr),row-gutter:16pt,
      ..(coverrow([学　　院：],fld("school")),coverrow([专　　业：],fld("major")),
      coverrow([姓　　名：],names.join("、")),coverrow([班　　级：],fld("student_class")),
      coverrow([学　　号：],fld("student_id")),coverrow([指导教师：],[#fld("advisor") #if fld("advisor_title")!=""{[(#fld("advisor_title"))]}]),
      coverrow([评定成绩：],fld("grade"))).flatten())
  }))
  v(1.7fr)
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
  set page(..sheet,footer:none)
  if allnodes(slots.body).any(root) or available.len()>0{
    v(14pt)
    centered([目　录],22pt,f:ss,w:"bold")
    v(73pt)
    centered([第一部分　毕业论文（或设计说明书）],18pt,f:ss)
    v(47pt)
    align(center,block(width:88%,{
      set text(size:14pt)
      set par(first-line-indent:0pt)
      [一、毕业论文（或设计说明书） #box(width:1fr,repeat[.]) #context link(<paper-open>)[1–#counter(page).at(locate(<paper-close>)).first()]]
      v(83pt)
      centered([第二部分　过程管理资料],18pt,f:ss)
      v(45pt)
      for a in available{
        block(below:17pt,[#a.at(1) #box(width:1fr,repeat[.]) #context link(label(a.at(0)))[#{let n=counter(page).at(locate(label(a.at(0)))).first(); if pagecount(a)==1{str(n)}else{[ #n–#(n+pagecount(a)-1)]}}]])
      }
    }))
    mb()
  }
  let length(x)=if x==none{0}else{str(x).len()}
  let compact = (length(names.join("、"))>45 or length(fld("advisor"))>24 or length(fld("advisor_title"))>18 or length(fld("student_id"))>14 or length(fld("school"))>40 or length(fld("major"))>40 or length(zhtitle)>120)
  v(if compact{30pt}else{97pt})
  centered([#cohort 届本科生毕业论文（设计）],22pt,f:ss,w:"bold")
  v(if compact{22pt}else{60pt})
  centered(zhtitle,22pt,f:ss,w:"bold")
  v(if compact{20pt}else{55pt})
  align(center,block(width:if compact{92%}else{79%},{
    set text(size:15pt,weight:"bold")
    set par(first-line-indent:0pt)
    if compact{
      grid(columns:(122pt,1fr),align:left+top,inset:(x:5pt,y:4pt),
        [学　　　院：],fld("school"),
        [专　　　业：],fld("major"),
        [学 生 姓 名：],names.join("、"),
        [班　　　级：],fld("student_class"),
        [学　　　号：],fld("student_id"),
        [指导教师姓名：],fld("advisor"),
        [职　　　称：],fld("advisor_title"),
        [提 交 日 期：],if fld("date")==""{[年　月　日]}else{fld("date")},
      )
    }else{
      grid(columns:(122pt,78pt,1fr),align:left+top,inset:(x:5pt,y:6.4pt),
        [学　　　院：],grid.cell(colspan:2,fld("school")),
        [专　　　业：],grid.cell(colspan:2,fld("major")),
        [学 生 姓 名：],grid.cell(colspan:2,names.join("、")),
        [班　　　级：],fld("student_class"),[学号 #fld("student_id")],
        [指导教师姓名：],fld("advisor"),[职称 #fld("advisor_title")],
        [提 交 日 期：],grid.cell(colspan:2,if fld("date")==""{[年　月　日]}else{fld("date")}),
      )
    }
  }))
  v(1fr)
  centered(if fld("date")==""{[年　月]}else{fld("date")},15pt)
  mb()
  set page(..sheet,header:running,header-ascent:1%,footer:none)
  v(1pt)
  centered(entitle,18pt,f:latin-serif,w:"bold")
  if not blind and names.len()>0{v(49pt);centered([By #names.join(", ")],14pt,f:latin-serif,w:"bold")}
  v(55pt)
  centered([A thesis \ Submitted to the Department of Foreign Languages of \ Hainan Tropical Ocean University \ In partial fulfillment of the requirements \ For the degree of \ Bachelor of Arts],14pt,f:latin-serif,w:"bold")
  mb()
  set page(..sheet,header:running,header-ascent:1%,footer:none)
  let cn-abs=if "abstract-zh" in slots{"abstract-zh"}else if "abstract-en" in slots{"abstract"}else{"abstract-zh"}
  let en-abs=if "abstract-en" in slots{"abstract-en"}else{"abstract"}
  for (lng,eng) in ((cn-abs,false),(en-abs,true)){
    if lng in slots{
      v(14pt)
      centered(if eng{entitle}else{zhtitle},18pt,f:if eng{latin-serif}else{ss},w:"bold")
      v(76pt)
      centered(if eng{[ABSTRACT]}else{[摘　要]},15pt,f:if eng{latin-serif}else{ss},w:if eng{"bold"}else{"regular"})
      v(18pt)
      x(lng)
      v(20pt)
      {
        set par(first-line-indent:0pt)
        let keys=if eng and meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
        if keys.len()>0{[#text(if eng{[Keywords: ]}else{[关键词：]},font:if eng{latin-serif}else{ss},size:14pt,weight:"bold")#text(keys.join(if eng{", "}else{"，"}),font:if eng{latin-serif}else{ss},size:14pt)]}
      }
      mb()
    }
  }
  if not blind and "acknowledgements" in slots{
    centered([Acknowledgements],16pt,f:latin-serif,w:"bold")
    v(25pt)
    x("acknowledgements")
    mb()
  }
  if allnodes(slots.body).any(root){
    v(10pt)
    centered([CONTENTS],16pt,f:latin-serif,w:"bold")
    v(24pt)
    show outline.entry: it=>text(it,font:latin-serif,size:12pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    outline(title:none,depth:3,indent:d=>if d==1{0pt}else if d==2{24pt}else{40pt})
  }
  mb()
  set page(..sheet,header:running,header-ascent:1%,footer:context align(center,text(counter(page).display("1"),size:9pt,font:latin-serif)),footer-descent:2%)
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
    } else { tail([Conclusion]);x("conclusion") }}
  if slots.bibliography not in (none,[]){tail([References]);render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)}
  if "appendix" in slots{
    let i=0
    let nodes=allnodes(x("appendix"))
    let first=nodes.position(root)
    if first!=none and first>0{
      let intro=nodes.slice(0,first)
      let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
      nodes=anchor+(nodes.at(first),)+intro+nodes.slice(first+1)
    }
    if not nodes.any(root){i+=1;tail([Appendix #i])}
    for a in nodes{if root(a){i+=1;mb();labelled-heading(a,heading([Appendix #i　#a.body],numbering:none))}else{a}}
  }
  [#metadata(none) <paper-close>]
  for a in available{
    mb()
    let k=a.at(0)
    [#metadata(none) #label(k)]
    oni-embed-pdf-pages(attachment(a),pages:range(1,pagecount(a)+1))
  }
}
