#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)={let value=meta.at(k,default:"");if value in (none,"",[],[ ]){""}else{str(value)}}
  let s(k)=slots.at(k,default:none)
  let p(k)=s(k) not in (none,[],[ ])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(v=>v!=none and v!="")}
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:20mm),numbering:none)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let centered(t,fs:22pt,face:zh-sans)=block(width:100%,above:12pt,below:12pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    align(center,text(t,font:face,size:fs,weight:"bold"))
  })
  if not meta.is_blind and (m("title")!="" or names.map(str).join("、") not in (none,"",[],[ ]) or ("submission_date","defense_date","supervisor","student_id").any(k=>m(k)!="")){
    v(32mm)
    block(width:100%,{
      set text(font:zh-sans,size:16pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      align(left,m("title"))
      if m("title_en")!=""{v(10pt);align(left,underline(m("title_en")))}
    })
    v(1fr)
    {set text(size:14pt);set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
      for x in (("毕业设计（论文）共",m("page_count")),("图纸共",m("drawing_count")),("完成日期",m("submission_date")),("答辩日期",m("defense_date")),("学生姓名",names.map(str).join("、")),("学号",m("student_id")),("指导教师",m("supervisor"))){
        if x.last() not in ("",none,[],[ ]){align(left,[#x.first()：#x.last()])}
      }
    }
    pagebreak(weak:true)
    if p("abstract") or p("body") or p("abstract-en"){
      centered([辽宁工程技术大学],fs:16pt)
      centered([本科毕业设计（论文）学生诚信承诺保证书],fs:16pt)
      [本人郑重承诺：《#m("title")》毕业设计（论文）的内容真实、可靠，系本人在 #m("supervisor") 指导教师的指导下，独立完成。如果存在弄虚作假、抄袭的情况，本人承担全部责任。]
      v(30pt)
      align(right,[学生签名：#h(35mm) 年　月　日])
      v(35mm)
      centered([辽宁工程技术大学],fs:16pt)
      centered([本科毕业设计（论文）指导教师诚信承诺保证书],fs:16pt)
      [本人郑重承诺：我已按学校相关规定对 #names.map(str).join("、") 同学的毕业设计（论文）的选题与内容进行了指导和审核，确认由该生独立完成。如果存在弄虚作假、抄袭的情况，本人承担指导教师相关责任。]
      v(30pt)
      align(right,[指导教师签名：#h(25mm) 年　月　日])
      pagebreak(weak:true)
    }
  }
  set page(numbering:"I",number-align:right+bottom)
  counter(page).update(1)
  if p("abstract"){
    centered([摘要]);s("abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,{set par(first-line-indent:0pt);text([关键词],font:zh-sans,weight:"bold");linebreak();meta.keywords_list.join("；")})}
    pagebreak(weak:true)
  }
  if p("abstract-en"){
    centered([Abstract],face:latin-serif);{set text(font:latin-serif);s("abstract-en")
    if meta.at("keywords_en_list",default:()).len()>0{block(width:100%,above:8pt,{set par(first-line-indent:0pt);strong([Key words]);linebreak();meta.keywords_en_list.join("; ")})}}
    pagebreak(weak:true)
  }
  if nodes(slots.body).any(c=>c.func()==heading){
    set page(numbering:none)
    centered([目录])
    {set par(first-line-indent:0pt,justify:false);show outline.entry:e=>{set text(size:14pt,font:if e.level==1{zh-sans}else if e.level==3{zh-kai}else{zh-serif});e};outline(title:none,depth:3,indent:0pt)}
    pagebreak(weak:true)
  }
  set page(numbering:"1",number-align:right+bottom,header:context{
    set par(first-line-indent:0pt,justify:false);set text(font:zh-serif,size:10.5pt)
    align(center,if calc.odd(counter(page).get().first()){[辽宁工程技术大学毕业设计（论文）]}else{[ #names.map(str).join("、")#if names.map(str).join("、") not in (none,"",[],[ ]) and m("title")!=""{[：]}#m("title")]})
  })
  counter(page).update(1)
  set heading(numbering:"1.1.1")
  show heading:h=>{
    if h.level==1 and h.numbering!=none{pagebreak(weak:true);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    let fs=if h.level==1{18pt}else if h.level==2{15pt}else if h.level==3{14pt}else{12pt}
    set text(font:zh-sans,size:fs,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    block(width:100%,above:12pt,below:8pt,sticky:true,if h.numbering==none{align(center,h)}else{align(left,h)})
  }
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first()-#n)],supplement:[式])
  set footnote(numbering:page-footnotes("①"))
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  slots.body
  if p("acknowledgements") and not meta.is_blind{pagebreak(weak:true);heading([致谢],numbering:none);s("acknowledgements")}
  if p("bibliography") or p("bib_manual"){
    pagebreak(weak:true);heading([参考文献],numbering:none)
    {set text(size:10.5pt);set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    if slots.bib_entries.len()>0{if p("bib_manual"){s("bib_manual")};oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)}else if p("bibliography"){render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)}else{s("bib_manual")}}
  }
  if p("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"附录 A.1")
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first())-#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())-#n)])
    if not nodes(s("appendix")).any(c=>c.func()==heading and c.depth==1){heading([])}
    s("appendix")
  }
}
