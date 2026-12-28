#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let d=g("degree-type",d:"master")
  let zh-degree=(master:"碩士論文",doctor:"博士論文",technical:"技術報告",written:"書面報告",practice:"專業實務報告").at(d,default:"碩士論文")
  let en-degree=(master:"Master’s Thesis",doctor:"Doctoral Dissertation",technical:"Technical Report",written:"Written Report",practice:"Professional Practice Report").at(d,default:"Master’s Thesis")
  let printing=g("output-mode",d:"electronic")=="print"
  let named=not meta.is_blind
  let primary=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let trans=if named{g("author-translation")}else{""}
  let zh-name=if en{trans}else{primary}
  let en-name=if en{primary}else{trans}
  let zh-advisor=if named{if en{g("advisor-translation")}else{g("advisor")}}else{""}
  let en-advisor=if named{if en{g("advisor")}else{g("advisor-translation")}}else{""}
  let zh-dept=if en{g("department-translation")}else{g("department")}
  let en-dept=if en{g("department")}else{g("department-translation")}
  let zh-title=if en{g("title-translation")}else{meta.title}
  let en-title=if en{meta.title}else{g("title-translation")}
  let fs=if g("body-size",d:"13")=="12"{12pt}else if g("body-size",d:"13")=="14"{14pt}else{13pt}
  let lead=fs*.725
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
  set text(font:if en{latin-serif}else{zh-kai},size:fs,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:2em,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let zh-college=if en{g("college-translation")}else{g("college")}
  let en-college=if en{g("college")}else{g("college-translation")}
  let zh-program=if en{g("program-translation")}else{g("program")}
  let en-program=if en{g("program")}else{g("program-translation")}
  let date=g("publication-date")
  let dates=date.split("-")
  let roc=if dates.len()==2 and dates.first().match(regex("^\d{4}$"))!=none and dates.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none{[中華民國 #str(int(dates.first()) - 1911) 年 #str(int(dates.last())) 月]}else{date}
  let western=if dates.len()==2 and dates.first().match(regex("^\d{4}$"))!=none and dates.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none{[ #("January","February","March","April","May","June","July","August","September","October","November","December").at(int(dates.last()) - 1) #dates.first()]}else{date}
  set page(paper:"a4",margin:25.4mm,numbering:none)
  // Central cover and title page are identical, no logo and no embedded official documents.
  let cover()={
    zh(center-line([國立臺灣師範大學#zh-college],size:18pt),kind:"emph")
    if has(zh-dept){zh(center-line(zh-dept,size:18pt),kind:"emph")}
    if has(zh-program){zh(center-line(zh-program,size:18pt),kind:"emph")}
    zh(center-line(zh-degree,size:18pt),kind:"emph")
    if has(en-program){text-en(center-line(en-program,size:14pt))}
    if has(en-dept){text-en(center-line(en-dept,size:14pt))}
    if has(en-college){text-en(center-line(en-college,size:14pt))}
    text-en(center-line([National Taiwan Normal University],size:16pt))
    text-en(center-line(en-degree,size:16pt))
    v(1fr)
    zh(center-line(zh-title,size:18pt),kind:"emph")
    text-en(center-line(en-title,size:18pt))
    v(1fr)
    if named{
      zh(center-line(zh-name,size:18pt),kind:"emph")
      text-en(center-line(en-name,size:18pt))
      v(1fr)
      zh(center-line([指導教授：#zh-advisor],size:18pt),kind:"emph")
      text-en(center-line([Advisor: #en-advisor],size:18pt))
      v(1fr)
    }
    zh(center-line(roc,size:18pt),kind:"emph")
    text-en(center-line(western,size:18pt))
  }
  cover()
  next()
  if printing{
    // Central physical order requires one unnumbered blank page after cover.
    v(1pt)
    pagebreak(weak:false)
    cover()
    next()
    if named{
      if has(s("authorization")){s("authorization");next()}
      if has(s("approval")){s("approval");next()}
    }
  }
  set page(margin:(top:25.4mm,bottom:25.4mm,left:31.8mm,right:31.8mm),numbering:"i",number-align:center,footer-descent:5.77mm)
  counter(page).update(1)
  let pre-title(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:18pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and has(s("acknowledgements")){
    pre-title(if en{[Acknowledgements]}else{zh([謝辭],kind:"emph")},listed:false)
    s("acknowledgements")
    next()
  }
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
      title-heading(zh([中文摘要],kind:"emph"),listed:false)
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
      title-heading([Abstract],listed:false)
      eabs
      parbreak()
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{clean([#strong[Keywords:] #keys.join(", ")])}
    })
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目　次],kind:"emph")},listed:false)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if not en and e.body()==[Abstract]{zh([英文摘要])}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:4)
    next()
  }
  let listing(c,target)=context if query(target).len()>0{
    title-heading(c,listed:false)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,link(e.element.location(),
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
      [#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,target:target)
    next()
  }
  listing(if en{[List of Tables]}else{zh([表次],kind:"emph")},figure.where(kind:table,outlined:true))
  listing(if en{[List of Figures]}else{zh([圖次],kind:"emph")},figure.where(kind:image,outlined:true))
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:lead)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure.caption(position:if g("figure-caption-position",d:"above")=="above"{top}else{bottom},separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
  show heading:set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:6.7pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:if en{fs}else{18pt},weight:"bold")
  show heading.where(level:2):set text(size:if en{fs}else{16pt},weight:"bold")
  show heading.where(level:3):set text(size:if en{fs}else{14pt},weight:"bold",style:if en{"italic"}else{"normal"})
  show heading.where(level:2):set align(if en{left}else{center})
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:2):set block(above:4.7pt,below:6.7pt,sticky:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{if en{[Chapter #n.first() ]}else{[第#numbering("一",n.first())章　]}}
    else if not en and g("heading-style",d:"chinese")=="chinese"{
      if n.len()==2{[第#numbering("一",n.last())節　]}else if n.len()==3{numbering("壹、",n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸")}else if n.len()==4{numbering("一、",n.last())}else if n.len()==5{numbering("（一）",n.last())}else{numbering("1.",n.last())}
    }else{numbering("1.1",..n)}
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
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        markers.join()
        hd
      }
      content.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    title-heading(if en{[References]}else{zh([參考文獻],kind:"emph")})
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
