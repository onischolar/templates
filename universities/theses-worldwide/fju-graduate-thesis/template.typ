#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let doctor=g("degree-type",d:"master")=="doctor"
  let zh-degree=if doctor{"博士論文"}else{"碩士論文"}
  let en-degree=if doctor{"Doctoral Dissertation"}else{"Master Thesis"}
  let mode=g("output-mode",d:"electronic")
  let printing=mode!="electronic"
  let mirror=mode=="duplex"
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
  let fs=14pt
  let lead=10.15pt
  let single=2.1pt
  let next()=pagebreak(weak:true)
  let zh(c,kind:"serif")=oni-passage("zh-TW",c,kind:kind)
  let text-en(c)={set text(font:latin-serif,lang:"en");c}
  let center-line(c,size:12pt,bold:false,line-lead:lead)=block(width:100%,align(center,{
    set text(size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:line-lead,spacing:line-lead,justify:false)
    c
  }))
  let clean(c)={set par(first-line-indent:0pt,leading:single,spacing:single,justify:false);c}
  set document(title:meta.title,author:())
  set text(font:if en{latin-serif}else{zh-kai},size:fs,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:2em,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let date=g("publication-date")
  let dates=date.split("-")
  let valid=dates.len()==2 and dates.first().match(regex("^[0-9]{4}$"))!=none and dates.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let roc=if valid{[中華民國 #str(int(dates.first()) - 1911) 年 #str(int(dates.last())) 月]}else{date}
  let western=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(dates.last()) - 1) #dates.first()]}else{date}
  set page(paper:"a4",margin:30mm,numbering:none)
  let cover()={
    let cl(c)=center-line(c,size:20pt,line-lead:7pt)
    zh(cl([天主教輔仁大學#zh-dept#zh-degree]),kind:"emph")
    if en{cl([Fu Jen Catholic University]);cl(en-dept);cl(en-degree)}
    v(.5fr)
    if named{zh(cl([指導教授：#zh-advisor]),kind:"emph");if en{cl([Advisor: #en-advisor])}}
    v(2fr)
    zh(cl(if has(zh-title){zh-title}else{meta.title}),kind:"emph")
    if en{cl(en-title)}
    v(2fr)
    if named{zh(cl([研究生：#zh-name 撰]),kind:"emph");if en{cl([Graduate: #en-name])}}
    v(.25fr)
    zh(cl(roc),kind:"emph")
  }
  if printing{cover();next()}
  // The title page is identical to the cover; show neither cover folio.
  cover()
  next()
  set page(numbering:"i",number-align:center,footer-descent:8mm)
  counter(page).update(1)
  if named and has(s("approval")){s("approval");next()}
  // The library now receives copyright forms separately; only include these slots if the department requires them.
  if named and has(s("authorization")){s("authorization");next()}
  if named and has(s("signer-instructions")){s("signer-instructions");next()}
  let title-heading(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:20pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let pages()=context{
    let last=query(<fju-last>).first(default:none)
    if last!=none{counter(page).at(last.location()).first()}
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
      title-heading(zh([中文摘要],kind:"emph"),listed:true)
      clean([論文題目：#zh-title])
      clean([系所名稱：#zh-dept])
      if named{clean([研究生：#zh-name]);clean([指導教授：#zh-advisor])}
      clean([論文總頁數：#pages()])
      let kw=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      if has(kw){clean([關鍵字：#kw])}
      v(lead)
      zabs
    },kind:"emph")
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    text-en({
      title-heading([Abstract],listed:true)
      clean([Title: #en-title])
      clean([Department: #en-dept])
      if named{clean([Graduate: #en-name]);clean([Advisor: #en-advisor])}
      clean([Total pages: #pages()])
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{clean([Keywords: #keys.join(", ")])}
      v(lead)
      eabs
    })
    next()
  }
  if named and has(s("acknowledgements")){
    title-heading(if en{[Acknowledgments]}else{zh([謝辭],kind:"emph")},listed:true)
    s("acknowledgements")
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目錄],kind:"emph")},listed:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:2)
    next()
  }
  let listing(c,target)=context if query(target).len()>0{
    title-heading(c,listed:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,link(e.element.location(),
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
      [#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,target:target)
    next()
  }
  listing(if en{[List of Tables]}else{zh([表目錄],kind:"emph")},figure.where(kind:table,outlined:true))
  listing(if en{[List of Figures]}else{zh([圖目錄],kind:"emph")},figure.where(kind:image,outlined:true))
  set page(numbering:"1",number-align:center)
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(if c.position==top{left}else{center},c))
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set align(left)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
  show heading:set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:18pt,weight:"bold")
  show heading.where(level:2):set text(size:16pt,weight:"bold")
  show heading.where(level:3):set text(size:14pt,weight:"bold")
  show heading.where(level:4):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set align(left)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:2):set block(above:lead,below:lead,sticky:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if en{
      if n.len()==1{[Chapter #n.first()]}else{numbering("1.1",..n)}
    }else if n.len()==1{[第#numbering("一",n.last())章]}
    else if n.len()==2{[第#numbering("一",n.last())節]}
    else{numbering(("壹、","一、","（一）","1.").at(calc.min(n.len()-3,3)),n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸")}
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
    title-heading(if en{[References]}else{zh([參考書目],kind:"emph")})
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,hanging-indent:2em,entry-spacing:lead)}else{clean(s("bib_manual"))}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{if en{[Appendix #numbering("A",ns.pos().first()) ]}else{[附錄 #numbering("A",ns.pos().first())　]}}else{numbering("A.1",..ns.pos())},supplement:if en{[Appendix]}else{[附錄]})
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):set text(size:12pt,weight:"bold")
    show heading.where(level:1):set align(left)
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
  if not doctor and named and has(s("vita")){block(width:100%,above:6pt,below:6pt,[個人簡歷列於博士論文版式；如為博士論文，請選擇博士學位。])}
  if doctor and named and has(s("vita")){
    next()
    title-heading(if en{[Vita]}else{zh([作者簡歷])})
    s("vita")
  }
  [#metadata(none)<fju-last>]
  if printing{
    next()
    set page(numbering:none)
    v(1pt)
  }
}
