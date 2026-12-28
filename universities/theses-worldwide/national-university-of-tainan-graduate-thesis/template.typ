#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let en=m("language",d:"zh")=="en" or meta.at("lang",default:"").starts-with("en")
  show: oni-academic-defaults.with(table-align:left)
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
  let work=("abstract","abstract-en","abstract-zh","body","acknowledgements","acknowledgements-en","acknowledgements-zh","approval","authorization","dedication","appendix","bibliography","bib_manual","abbreviations","vita").any(k=>has(s(k)))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  let zh-font=("Times New Roman",)+zh-kai
  let en-font=("Times New Roman",)+latin-serif
  let font=if en{en-font}else{zh-font}
  let gap=if en{if m("line_spacing",d:"onehalf")=="double"{12pt}else{8.7pt}}else{4pt}
  set text(font:font,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:if en{2em}else{2em},all:true),justify:true)
  let center-line(c,size:12pt,font:font,bold:false)=block(width:100%,align(center,{
    set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    c
  }))
  let front(t,b,listed:true,size:18pt,font:font)={
    next()
    show heading:set text(font:font,size:size,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:0pt,below:18pt,sticky:true)
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(size:20pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:18pt)
  show heading.where(level:3):set text(size:16pt)
  show heading.where(level:4):set text(size:14pt)
  show heading.where(level:5):set text(size:14pt)
  set figure(gap:6pt,numbering:"1")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt,justify:false)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(left)
  show figure.caption.where(kind:table):set align(left)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let folio(num)=context align(center,text(font:en-font,size:12pt,counter(page).display(num)))
  let title-heading(t)=if en{t}else{t}
  let refs-label=if en{[References]}else{[參考文獻]}
  let toc-label=if en{[Table of Contents]}else{[目次]}
  let table-label=if en{[List of Tables]}else{[表目次]}
  let figure-label=if en{[List of Figures]}else{[圖目次]}
  let abstract-zh()={
    set text(font:zh-font,lang:"zh",region:"TW")
    if en{if has(s("abstract-zh")){s("abstract-zh")}}else{
      s("abstract")
      if has(s("abstract-zh")){parbreak();s("abstract-zh")}
    }
    let words=if en{m("keywords_zh")}else{meta.keywords_list.join("、")}
    if has(words){parbreak();block([關鍵字：#words],above:6pt)}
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

  let paper-copy=m("edition",d:"electronic")=="paper"
  let toc-label=if en{[Table of Contents]}else{[目次]}
  let table-label=if en{[List of Tables]}else{[表次]}
  let figure-label=if en{[List of Figures]}else{[圖次]}
  let chinese-year=if valid{str(int(dt.first()) - 1911).clusters().map(ch=>("〇","一","二","三","四","五","六","七","八","九").at(int(ch))).join()}else{""}
  let roc-cover=if valid{[中華民國#chinese-year#h(0pt)年#numbering("一",int(dt.last()))月]}else{roc}
  let wm-cover=align(center+horizon,image("watermark.jpg",width:92mm,alt:"國立臺南大學標誌浮水印"))
  let wm-body=align(center+horizon,image("watermark.jpg",width:65mm,alt:"國立臺南大學標誌浮水印"))
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:25mm,bottom:25mm),numbering:none,background:wm-cover)
  center-line([國立臺南大學],size:28pt,font:zh-font)
  v(.35fr)
  if has(m("department")){center-line(m("department"),size:24pt,font:zh-font)}
  v(.28fr)
  center-line([#degree-zh#h(0pt)論文],size:24pt,font:zh-font,bold:true)
  v(.48fr)
  if has(title-zh){center-line(title-zh,size:18pt,font:zh-font)}
  v(.7fr)
  if has(title-en){center-line(title-en,size:18pt,font:en-font)}
  v(.4fr)
  if has(advisor) or has(name-zh) or has(name-en){
    set text(font:zh-font,size:18pt)
    set par(first-line-indent:0pt,justify:false,spacing:6pt)
    if has(advisor){grid(columns:(6.5em,1fr),align:(right,left),[指導教授：],advisor)}
    if has(name){grid(columns:(6.5em,1fr),align:(right,left),[研究生：],if has(name-zh){name-zh}else{name-en})}
  }
  v(.6fr)
  if has(roc-cover){center-line(roc-cover,size:16pt,font:zh-font,bold:true)}
  if work{
    next()
    set page(background:none)
    if has(title-zh){center-line(title-zh,size:16pt,font:zh-font)}
    if has(title-en){center-line(title-en,size:16pt,font:en-font)}
    v(.65fr)
    if named and (has(name-zh) or has(name-en)){
      center-line([by],font:en-font)
      v(12pt)
      center-line([#name-en #if has(name-en) and has(name-zh){[(#name-zh)]}else if has(name-zh){name-zh}],font:en-font)
    }
    v(.7fr)
    center-line([A #if doctor{[dissertation]}else{[thesis]} submitted in partial fulfillment of the requirements],font:en-font)
    center-line([for the #if has(m("degree_en")){m("degree_en")}else if doctor{[Doctor of Philosophy]}else{[Master’s]} degree],font:en-font)
    if has(m("department_en")){center-line([in #m("department_en")],font:en-font)}
    if has(m("college_en")){center-line([in the #m("college_en")],font:en-font)}
    center-line([at the National University of Tainan],font:en-font)
    center-line([Tainan, Taiwan],font:en-font)
    v(.85fr)
    if has(advisor) or has(en-advisor){center-line([Advisor: #en-advisor #if has(advisor) and has(en-advisor){[(#advisor)]}else if has(advisor){advisor}],font:en-font)}
    if has(western){center-line(western,font:en-font)}
    if has(roc-cover){center-line(roc-cover,font:zh-font)}
    if named and paper-copy and has(s("authorization")){next();s("authorization")}
    if named and has(s("approval")){next();s("approval")}
    else if named and has(name) and has(m("committee")){
      next()
      center-line(if en{[National University of Tainan]}else{[國立臺南大學論文口試委員會審定書]},size:18pt)
      if en{center-line([Verification Letter from the Oral Examination Committee for Graduate Students],size:16pt,font:en-font)}
      v(14pt)
      set par(first-line-indent:0pt,justify:false,spacing:6pt)
      if en{[The #if doctor{[dissertation]}else{[thesis]} submitted by #name for the #m("department_en") program, entitled #title-en, is qualified for the #if doctor{[Ph.D.]}else{[master’s]} degree through verification by the committee.]}else{
        [本校 #m("department") #name 君所提之論文：];parbreak();title-zh;parbreak();[經本委員會審查，符合#degree-zh#h(0pt)學位論文標準。]
      }
      let signature(label,n)=grid(columns:(40mm,1fr),align:left,column-gutter:6pt,label,block({n;v(16pt);line(length:90%,stroke:.5pt)}))
      v(18pt)
      for (i,n) in m("committee").split(";").filter(x=>has(x)).enumerate(){signature(if en{if i==0{[Convener:]}else{[Member:]}}else if i==0{[召集人：]}else{[委員：]},n);v(6pt)}
      if has(advisor) or has(en-advisor){signature(if en{[Advisor:]}else{[指導教授：]},if en{en-advisor}else{advisor})}
      if has(m("chair")){signature(if en{[Department chair:]}else{[系所主任：]},m("chair"))}
      if has(m("approval_date")){center-line(m("approval_date"),size:14pt)}
    }
    next()
    if paper-copy and m("duplex",d:"single")=="double"{set page(margin:(inside:30mm,outside:20mm,top:25mm,bottom:25mm))}
    set page(numbering:"i",footer:folio("i"),footer-descent:6mm,background:none)
    counter(page).update(1)
    if named and has(s("acknowledgements")){front(if en{[Acknowledgements]}else{[謝辭]},s("acknowledgements"))}
    if zh-abs{
      next()
      if has(title-zh){center-line(title-zh,size:16pt,font:zh-font)}
      if named and (has(name-zh) or has(advisor)){grid(columns:(1fr,1fr),align:(left,right),if has(name-zh){[學生：#name-zh]}else{[]},if has(advisor){[指導教授：#advisor]}else{[]})}
      if has(m("department")){center-line([國立臺南大學#m("department")],size:14pt)}
      v(16pt)
      {show heading:set text(size:16pt,weight:"bold");show heading:set align(center);heading(numbering:none,[中文摘要])}
      abstract-zh()
    }
    if en-abs{
      next()
      if has(title-en){center-line(title-en,size:16pt,font:en-font)}
      if named and (has(name-en) or has(en-advisor)){grid(columns:(1fr,1fr),align:(left,right),if has(name-en){[Student: #name-en]}else{[]},if has(en-advisor){[Advisor(s): #en-advisor]}else{[]})}
      if has(m("department_en")){center-line([#m("department_en"), National University of Tainan],size:14pt,font:en-font)}
      v(16pt)
      {show heading:set text(size:16pt,weight:"bold",font:en-font);show heading:set align(center);heading(numbering:none,[ABSTRACT])}
      abstract-en()
    }
    context{
      if query(heading.where(outlined:true)).len()>0{
        front(toc-label,{
          set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
          show outline.entry:set text(size:12pt,weight:"regular")
          outline(title:none,depth:3,indent:1em)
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
    set page(numbering:"1",footer:folio("1"),footer-descent:6mm,background:context if counter(page).get().first()==1{wm-body}else{none})
    counter(page).update(1)
    set math.equation(numbering:"(1)")
    show ref:r=>context{
      let e=r.element
      if not en and e!=none and e.func()==math.equation and r.supplement==auto{link(e.location(),[(#counter(math.equation).at(e.location()).first())式])}else{r}
    }
    set figure(numbering:n=>numbering("1-1",counter(heading).get().first(),n))
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1{if en{[Chapter #a.first()]}else{[第#numbering("一",a.first())章]}}
      else if a.len()==2{if en{numbering("1.1",..a)}else{[第#numbering("一",a.last())節]}}else if en{numbering("1.1",..a)}else{let k=a.last();numbering(if a.len()==3{"一、"}else if a.len()==4{"（一）"}else{"1."},k)}
    })
    show heading.where(level:1):h=>{
      if h.numbering==none{h}else{
        let n=counter(heading).at(h.location()).first()
        next()
        counter(footnote).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        block(width:100%,above:0pt,below:18pt,sticky:true,align(center,if en{[Chapter #n #h.body]}else{[第#numbering("一",n)章 #h.body]}))
      }
    }
    show heading.where(level:2):set align(center)
    s("body")
    if has(s("bibliography")) or has(s("bib_manual")){
      front(refs-label,{
        let entries=slots.at("bib_entries",default:())
        let manual=s("bib_manual")
        if entries.len()>0 and entries.all(e=>e.label==none) and m("style",d:"apa") in ("","apa","apa-6th-edition","apa-7th-edition","chicago-author-date"){
          if has(manual){manual;parbreak()}
          for (label,es) in ((if en{[Chinese sources]}else{[一、中文部分]},entries.filter(e=>e.lang=="zh")),(if en{[Western-language sources]}else{[二、西文部分]},entries.filter(e=>e.lang!="zh"))){
            if es.len()>0{
              block(above:12pt,below:6pt,sticky:true,strong(label))
              oni-bib-default(mode:"hanging",entries:es.sorted(key:e=>e.order),hanging-indent:2em,leading:4pt,entry-spacing:6pt)
            }
          }
        }else if has(s("bibliography")){
          render-bib(s("bibliography"),hanging-indent:2em,leading:4pt,entry-spacing:6pt)
        }else if has(manual){manual}
      })
    }
    if has(s("appendix")){
      let app=s("appendix")
      counter(heading).update(0)
      set figure(numbering:n=>numbering("A-1",counter(heading).get().first(),n))
      set heading(numbering:"A.1",supplement:if en{[Appendix]}else{[附錄]})
      show heading.where(level:1):h=>{
        next()
        let n=counter(heading).at(h.location()).first()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(footnote).update(0)
        block(width:100%,above:0pt,below:18pt,sticky:true,align(center,if en{[Appendix #numbering("A",n) #h.body]}else{[附錄 #numbering("A",n) #h.body]}))
      }
      show heading.where(level:2):set heading(supplement:if en{[Section]}else{[節]})
      show heading.where(level:3):set heading(supplement:if en{[Section]}else{[節]})
      if not nodes(app).any(root){heading(level:1,if en{[Supplementary material]}else{[補充資料]})}
      app
    }
    if has(s("vita")) and named{front(if en{[Curriculum Vitae]}else{[自傳或簡歷]},s("vita"))}
  }
}
