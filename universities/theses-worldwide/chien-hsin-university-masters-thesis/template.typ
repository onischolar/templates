#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let en=m("language",d:"zh")=="en" or meta.at("lang",default:"").starts-with("en")
  show: oni-academic-defaults
  let named=not meta.is_blind
  let name=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let name-zh=if en{if named{m("author_translation")}else{""}}else{name}
  let name-en=if en{name}else{if named{m("author_translation")}else{""}}
  let advisor=if named{m("advisor")}else{""}
  let en-advisor=if named{m("advisor_en")}else{""}
  let coadvisor=if named{m("coadvisor")}else{""}
  let en-coadvisor=if named{m("coadvisor_en")}else{""}
  let title-zh=if en{m("title_zh")}else{meta.title}
  let title-en=if en{meta.title}else{m("title_en")}
  let doctor=m("degree",d:"master")=="doctor"
  let degree-zh=if doctor{"博士"}else{"碩士"}
  let degree-en=if doctor{"Doctoral Dissertation"}else{"Master’s Thesis"}
  let dt=m("publication_date").split("-")
  let valid=dt.len()==2 and dt.first().match(regex("^[0-9]{4}$"))!=none and dt.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let roc=if valid{[中華民國 #str(int(dt.first()) - 1911) 年 #str(int(dt.last())) 月]}else{m("publication_date")}
  let western=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(dt.last()) - 1), #dt.first()]}else{m("publication_date")}
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let work=("abstract","abstract-en","abstract-zh","body","acknowledgements","acknowledgements-en","acknowledgements-zh","approval","authorization","contents_en","contents_zh","appendix","bibliography","bib_manual","abbreviations","vita").any(k=>has(s(k)))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  let zh-font=("Times New Roman",)+zh-kai
  let en-font=("Times New Roman",)+latin-serif
  let font=if en{en-font}else{zh-font}
  let gap=if en{8.7pt}else{15pt}
  set text(font:font,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:if en{.5in}else{2em},all:true),justify:true)
  let center-line(c,size:12pt,font:font,bold:false)=block(width:100%,align(center,{
    set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    c
  }))
  let front(t,b,listed:true,size:14pt,font:font)={
    next()
    show heading:set text(font:font,size:size,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:0pt,below:18pt,sticky:true)
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:18pt,below:18pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:12pt)
  show heading.where(level:5):set text(size:12pt)
  set figure(gap:6pt,numbering:"1")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt,justify:false)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let folio(num)=context align(center,move(dx:-5mm,text(font:en-font,size:12pt,counter(page).display(num))))
  let title-heading(t)=if en{t}else{t}
  let refs-label=if en{[References]}else{[參考文獻]}
  let toc-label=if en{[Table of Contents]}else{[目錄]}
  let table-label=if en{[List of Tables]}else{[表目錄]}
  let figure-label=if en{[List of Figures]}else{[圖目錄]}
  let abstract-zh()={
    set text(font:zh-font,lang:"zh",region:"TW")
    if en{if has(s("abstract-zh")){s("abstract-zh")}}else{
      s("abstract")
      if has(s("abstract-zh")){parbreak();s("abstract-zh")}
    }
    let words=if en{m("keywords_zh")}else{meta.keywords_list.join("、")}
    if has(words){parbreak();block([關鍵詞：#words],above:6pt)}
  }
  let abstract-en()={
    set text(font:en-font,lang:"en",region:"US")
    if en and has(s("abstract")){s("abstract")}
    if has(s("abstract-en")){if en and has(s("abstract")){parbreak()};s("abstract-en")}
    let words=if en{meta.keywords_list}else{meta.keywords_en_list}
    if words.len()>0{parbreak();block([Keywords: #words.join(", ")],above:6pt)}
  }
  let zh-abs=if en{has(s("abstract-zh"))}else{has(s("abstract")) or has(s("abstract-zh"))}
  let en-abs=has(s("abstract-en")) or (en and has(s("abstract")))
  let cover()={
    set text(font:zh-font)
    set par(first-line-indent:0pt,justify:false)
    v(2mm)
    center-line([健行科技大學],size:26pt,font:zh-font,bold:true)
    v(22pt)
    if has(m("department")){center-line(m("department"),size:26pt,font:zh-font,bold:true)}
    center-line([碩士論文],size:26pt,font:zh-font,bold:true)
    v(.9fr)
    if has(title-zh){center-line(title-zh,size:18pt,font:zh-font,bold:true)}
    if has(title-en){v(36pt);center-line(title-en,size:18pt,font:en-font,bold:true)}
    v(1fr)
    let rows=(([研究生：],if has(name-zh){name-zh}else{name-en}),([指導教授：],if has(advisor){advisor}else{en-advisor}),([共同指導教授：],if has(coadvisor){coadvisor}else{en-coadvisor})).filter(a=>has(a.last()))
    if rows.len()>0{
      set text(font:zh-font,size:18pt)
      align(center,grid(columns:(auto,85mm),align:(right,left),row-gutter:15pt,column-gutter:5pt,..rows.flatten()))
    }
    v(.5fr)
    if has(roc){center-line(roc,size:20pt,font:zh-font,bold:true)}
    v(3mm)
  }
  let paper=m("edition")=="paper"
  let wm=move(dx:5mm,align(center+horizon,image("watermark.png",width:160mm,alt:"健行科技大學論文浮水印")))
  set page(paper:"a4",margin:(left:35mm,right:30mm,top:30mm,bottom:30mm),numbering:none)
  cover()
  if work{
    if paper{next();cover()}
    next()
    set page(margin:(left:30mm,right:20mm,top:25mm,bottom:25mm))
    if named and (has(s("approval")) or has(m("committee"))){
      next()
      if has(s("approval")){s("approval")}
      else{
        center-line([健行科技大學 碩士學位論文口試委員會審定書],size:20pt,bold:true)
        v(25pt)
        [本校 #m("department") 研究生 #name-zh]
        parbreak()
        [所提論文：#title-zh]
        parbreak()
        [經口試委員會審查及口試及格，特此證明。]
        v(25pt)
        let sig(label,n)=grid(columns:(46mm,1fr),column-gutter:6pt,align:left,label,block(width:100%,{if has(n){n};v(16pt);line(length:100%,stroke:.5pt)}))
        for (i,n) in m("committee").split(";").map(str.trim).filter(has).enumerate(){sig(if i==0{[口試委員：]}else{[]},n);v(8pt)}
        sig([指導教授：],advisor)
        if has(coadvisor){v(8pt);sig([共同指導教授：],coadvisor)}
        v(8pt);sig([系所主任：],m("chair"))
        if has(m("approval_date")){v(18pt);center-line(m("approval_date"))}
      }
    }
    next()
    set page(numbering:"i",footer:folio("i"),footer-descent:12mm,background:wm)
    counter(page).update(1)
    if zh-abs{
      if has(title-zh){center-line(title-zh,size:14pt,font:zh-font,bold:true)}
      v(28pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      grid(columns:(1fr,1fr),align:(left,left),column-gutter:12pt,
        if has(name-zh){[研究生：#name-zh]}else{[]},
        {if has(advisor){[指導教授：#advisor]};if has(coadvisor){parbreak();[共同指導教授：#coadvisor]}})
      v(40pt)
      center-line([健行科技大學 #m("department")],font:zh-font)
      v(20pt)
      show heading:set align(center)
      heading(level:1,numbering:none,[中文摘要])
      set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
      abstract-zh()
    }
    if en-abs{
      next()
      set text(font:en-font,lang:"en")
      if has(title-en){center-line(title-en,size:12pt,font:en-font,bold:true)}
      v(12pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      grid(columns:(1fr,1fr),align:(left,left),column-gutter:12pt,
        if has(name-en){[Student: #name-en]}else{[]},
        {if has(en-advisor){[Advisor: #en-advisor]};if has(en-coadvisor){parbreak();[Co-Advisor: #en-coadvisor]}})
      v(14pt)
      if has(m("department_en")){center-line(m("department_en"),font:en-font)}
      center-line([Chien Hsin University of Science and Technology],font:en-font)
      v(12pt)
      show heading:set align(center)
      heading(level:1,numbering:none,[Abstract])
      set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
      abstract-en()
    }
    if named and has(s("acknowledgements")){front(if en{[Acknowledgements]}else{[誌謝]},s("acknowledgements"),font:font)}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front(toc-label,{
          set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
          show outline.entry:set text(size:12pt,weight:"regular")
          outline(title:none,depth:3,indent:2em)
        })
      }
      for (label,kind) in ((table-label,table),(figure-label,image)){
        if query(figure.where(kind:kind)).len()>0{
          front(label,{
            set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
            outline(title:none,target:figure.where(kind:kind),indent:1em)
          })
        }
      }
    }
    if has(s("abbreviations")){front(if en{[Symbols]}else{[符號說明]},s("abbreviations"))}
    next()
    set page(numbering:"1",footer:folio("1"),footer-descent:12mm)
    counter(page).update(1)
    set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>numbering("(1.1)",counter(heading).get().first(),n),supplement:if en{[Equation]}else{[式]})
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1{if en{[Chapter #a.first()]}else{[第#numbering("一",a.first())章]}}
      else{numbering("1.1",..a)}
    })
    show heading.where(level:1):h=>{
      if h.numbering==none{h}else{
        let n=counter(heading).at(h.location()).first()
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        counter(footnote).update(0)
        block(width:100%,above:0pt,below:18pt,sticky:true,align(center,if en{[Chapter #n #h.body]}else{[第#numbering("一",n)章 #h.body]}))
      }
    }
    s("body")
    if has(s("bibliography")) or has(s("bib_manual")){
      front(refs-label,{
        if has(s("bibliography")){render-bib(s("bibliography"),hanging-indent:2em,leading:4pt,entry-spacing:6pt)}else{s("bib_manual")}
      })
    }
    if has(s("appendix")){
      front(if en{[Appendices]}else{[附錄]},[],listed:true)
      let app=s("appendix")
      counter(heading).update(0)
      set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>numbering("(A.1)",counter(heading).get().first(),n))
      set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{if en{[Appendix #numbering("A",a.first())]}else{[附錄#numbering("一",a.first())]}}else{numbering("1.1",..a)}},supplement:if en{[Appendix]}else{[附錄]})
      show heading.where(level:1):h=>{
        if counter(heading).at(h.location()).first()>1{next()}
        let n=counter(heading).at(h.location()).first()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        counter(footnote).update(0)
        block(width:100%,above:0pt,below:18pt,sticky:true,align(left,if en{[Appendix #numbering("A",n) #h.body]}else{[附錄#numbering("一",n)：#h.body]}))
      }
      show heading.where(level:2):set heading(supplement:if en{[Section]}else{[節]})
      show heading.where(level:3):set heading(supplement:if en{[Section]}else{[節]})
      if not nodes(app).any(root){heading(level:1,if en{[Supplementary material]}else{[補充資料]})}
      app
    }
    if has(s("vita")) and named{front(if en{[Curriculum Vitae]}else{[自傳或簡歷]},s("vita"))}
  }
}
