#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let doctor=g("degree-type",d:"master")=="doctor"
  let zh-degree=if doctor{"博士論文"}else{"碩士論文"}
  let en-degree=if doctor{"Doctoral Dissertation"}else{"Master’s Thesis"}
  let publication=g("thesis-format",d:"traditional")=="publication"
  let printing=g("output-mode",d:"electronic")=="print"
  let named=not meta.is_blind
  let primary=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let zh-dept=if en{g("department-translation")}else{g("department")}
  let en-dept=if en{g("department")}else{g("department-translation")}
  let zh-title=if en{g("title-translation")}else{meta.title}
  let en-title=if en{meta.title}else{g("title-translation")}
  let fs=12pt
  let lead=if g("line-spacing",d:"1.5")=="2"{15.6pt}else{8.7pt}
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let zh(c,kind:"serif")=oni-passage("zh-TW",c,kind:kind)
  let text-en(c)={set text(font:latin-serif,lang:"en");c}
  let center-line(c,size:12pt,bold:false)=block(width:100%,align(center,{
    set text(size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    c
  }))
  let clean(c)={set par(first-line-indent:0pt,leading:single,spacing:single,justify:false);c}
  set document(title:meta.title,author:())
  set text(font:if en{latin-serif}else{zh-serif},size:fs,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:2em,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let date=g("publication-date")
  let dates=date.split("-")
  let valid=dates.len()==2 and dates.first().match(regex("^[0-9]{4}$"))!=none and dates.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let month=if valid{if int(dates.last()) in (7,8){6}else{int(dates.last())}}else{1}
  let roc=if valid{[中 華 民 國 #str(int(dates.first()) - 1911) 年 #str(month) 月]}else{date}
  let western=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(month - 1), #dates.first()]}else{date}
  set page(paper:"a4",margin:(top:49mm,bottom:46mm,left:25mm,right:25mm),numbering:none)
  // Attachments I and II specify the same format, in the thesis language.
  let cover()={
    set text(font:if en{latin-serif}else{zh-kai})
    if en{center-line([National Central University],size:26pt,bold:true)}else{zh(center-line([國　立　中　央　大　學],size:26pt,bold:true),kind:"emph")}
    v(1fr)
    if en{center-line(en-dept,size:22pt);center-line(en-degree,size:22pt)}else{zh(center-line(zh-dept,size:22pt),kind:"emph");zh(center-line(zh-degree,size:22pt),kind:"emph")}
    v(1.6fr)
    center-line(meta.title,size:22pt)
    v(1.6fr)
    if named{
      // The label/value information block remains centered as a whole, while both values are left aligned.
      align(center,block(width:75%,grid(columns:(42%,58%),column-gutter:4mm,row-gutter:4pt,align:(right+top,left+top),
        align(right,text(size:18pt,if en{[Graduate Student:]}else{[研 究 生：]})),text(size:18pt,primary),
        align(right,text(size:18pt,if en{[Advisor(s):]}else{[指導教授：]})),text(size:18pt,advisor))))
    }
    v(1fr)
    center-line(if en{western}else{roc},size:16pt)
  }
  cover()
  next()
  if not printing and named and (has(s("embargo")) or has(s("recommendation")) or has(s("publication-confirmation"))){block(width:100%,above:6pt,below:6pt,if en{[Authorization-related and publication confirmation forms are included in the print version. Select Print and the applicable thesis format.]}else{[延後公開、推薦及發表確認等表件於紙本模式輸出；請選擇紙本及適用的論文格式。]})}
  if printing and not publication and named and has(s("publication-confirmation")){block(width:100%,above:6pt,below:6pt,if en{[Publication confirmation is printed in the publication-based thesis format.]}else{[發表確認表於發表論文格式輸出。]})}
  if not publication and has(s("research-theme")){block(width:100%,above:6pt,below:6pt,if en{[Comprehensive research discussion is included in the publication-based thesis format. Select that format if applicable.]}else{[研究主軸綜合論述於發表論文格式輸出；適用時請選擇發表論文格式。]})}
  if printing{
    cover()
    next()
    set page(margin:(top:25mm,bottom:25mm,left:30mm,right:20mm))
    if named{
      for k in ("authorization","embargo","recommendation"){if has(s(k)){s(k);next()}}
    }
  }
  set page(margin:(top:25mm,bottom:25mm,left:30mm,right:20mm))
  if publication{
    if printing and named and has(s("publication-confirmation")){s("publication-confirmation");next()}
    if has(s("research-theme")){
      center-line(if en{[Comprehensive Research Discussion]}else{[研究主軸綜合論述]},size:16pt,bold:true)
      s("research-theme")
      next()
    }
  }
  if printing and named and has(s("approval")){s("approval");next()}
  set page(numbering:"i",number-align:center,footer-descent:5.77mm)
  counter(page).update(1)
  let title-heading(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:18pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let zabs=if en{s("abstract-zh")}else{merge-primary("abstract-zh")}
  if has(zabs){
    zh({
      center-line(zh(zh-title),size:15pt)
      v(15pt)
      title-heading(zh([摘　要]),listed:true)
      zabs
      parbreak()
      let kw=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      if has(kw){clean([#strong[關鍵字：]#kw])}
    },kind:"emph")
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    text-en({
      center-line(en-title,size:15pt)
      v(15pt)
      title-heading([ABSTRACT],listed:true)
      eabs
      parbreak()
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{clean([#strong[Keywords:] #keys.join(", ")])}
    })
    next()
  }
  if named and has(s("acknowledgements")){
    title-heading(if en{[Acknowledgments]}else{zh([誌謝])})
    s("acknowledgements")
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目錄])})
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if e.body()==[ABSTRACT]{if en{[English Abstract]}else{zh([英文摘要])}}else if e.body()==zh([摘　要]){if en{[Chinese Abstract]}else{zh([中文摘要])}}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:4)
    next()
  }
  let listing(c,target)=context if query(target).len()>0{
    title-heading(c)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,link(e.element.location(),
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
      [#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,target:target)
    next()
  }
  listing(if en{[List of Figures]}else{zh([圖目錄])},figure.where(kind:image,outlined:true))
  listing(if en{[List of Tables]}else{zh([表目錄])},figure.where(kind:table,outlined:true))
  if has(s("symbols")){
    title-heading(if en{[Explanation of Symbols]}else{zh([符號說明])})
    s("symbols")
    next()
  }
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:"1",gap:lead)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#n)],supplement:if en{[Formula]}else{[式]})
  show heading:set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:6.7pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set align(left)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(above:4.7pt,below:6.7pt,sticky:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{if en{[Chapter #numbering("I",n.first()) ]}else{numbering("一、",n.first())}}
    else if n.len()==2 or n.len()==3{numbering("1-1",..n)}
    else if n.len()==4{numbering("1.",n.last())}
    else{numbering("(1)",n.last())}
  },supplement:if en{[Chapter]}else{[章]})
  {
    let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
    let groups=()
    let header=none
    let body=()
    let lead-in=()
    let nodes=s("body").at("children",default:(s("body"),))
    let blank(n)=n in ([],[ ]) or n.func()==parbreak
    for e in nodes{
      if top(e){
        let k=body.enumerate().filter(q=>not blank(q.last())).last(default:none)
        let marker=if k!=none and k.last().func()==(context []).func(){body.slice(k.first())}else{()}
        if marker.len()>0{body=body.slice(0,k.first())}
        if header!=none or body.any(x=>not blank(x)){groups.push((header,lead-in,body))}
        header=e
        lead-in=marker
        body=()
      }else{body.push(e)}
    }
    if header!=none or body.len()>0{groups.push((header,lead-in,body))}
    for (i,(hd,markers,content)) in groups.enumerate(){
      if hd!=none{
        if i>0{next()}
        counter(footnote).update(0)
        markers.join()
        hd
      }
      content.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    title-heading(if en{[Bibliography]}else{zh([參考文獻])})
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,hanging-indent:2em,entry-spacing:lead)}else{clean(s("bib_manual"))}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{if en{[Appendix #numbering("A",ns.pos().first()) ]}else{[附錄 #numbering("A",ns.pos().first())　]}}else{numbering("A.1",..ns.pos())},supplement:if en{[Appendix]}else{[附錄]})
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):hd=>{
      next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      hd
    }
    let a=s("appendix")
    let cs=a.at("children",default:(a,))
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if cs.any(top){
      let i=cs.position(top)
      let prefix=cs.slice(0,i)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      cs.at(i)
      prefix.join()
      cs.slice(i+1).join()
    }else{heading(level:1,if en{[Supplementary Data]}else{[補充資料]});a}
  }
  if printing{next();set page(numbering:none);v(1pt)}
}
