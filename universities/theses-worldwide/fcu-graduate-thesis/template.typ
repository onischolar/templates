#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let doctor=g("degree-type",d:"master")=="doctor"
  
  

  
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
  let single=1.8pt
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
  let degree-label=if doctor{[博士論文]}else{[碩士論文]}
  let paper=g("output-mode",d:"electronic")=="print"
  let acad=if valid{int(dates.first()) - 1911 - (if int(dates.last()) < 8{1}else{0})}else{0}
  let acad-year=g("academic-year",d:if acad > 0{str(acad)}else{""})
  let roc-chinese=if valid{[中華民國 #numbering("一",int(dates.first()) - 1911) 年 #numbering("一",int(dates.last())) 月]}else{date}
  let wm=if has(s("watermark")){
    show figure:set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    align(center+horizon,s("watermark"))
  }else{none}
  let cover()={
    set text(font:zh-kai,lang:"zh",region:"TW")
    let cl(c,size:22pt)=center-line(c,size:size,line-lead:6pt)
    cl([逢 甲 大 學],size:32pt)
    cl(zh-dept,size:32pt)
    cl(degree-label,size:32pt)
    v(1fr)
    cl(zh-title,size:22pt)
    if has(en-title){v(12pt);text-en(cl(en-title,size:18pt))}
    v(1.3fr)
    if named{
      set text(size:22pt)
      grid(columns:(.6fr,auto,2fr,.6fr),align:left+top,column-gutter:6pt,row-gutter:8pt,
        [],[指導教授：],zh-advisor,[],
        [],[研 究 生：],zh-name,[])
    }
    v(.7fr)
    cl(roc-chinese)
  }
  set page(paper:"a4",margin:(left:3.17cm,right:3.17cm,top:2.54cm,bottom:2.54cm),numbering:none)
  if paper{cover();next()}
  set page(background:wm)
  cover()
  next()
  let folios=state("fcu-folio","i")
  let header=block(width:100%,align(left,text(size:10pt,if en{en-title}else{zh-title})))
  let footer=context {
    set text(size:9pt)
    set par(first-line-indent:0pt,justify:false)
    let legend=if en{[FCU e-Theses & Dissertations (#if valid{dates.first()}else{date})]}else{[逢甲大學 e-Theses & Dissertations（#acad-year 學年度）]}
    grid(columns:(1fr,auto,1fr),align:(left,center,right),column-gutter:4pt,[],counter(page).display(folios.get()),text(size:8pt,legend))
  }
  set page(numbering:"i",background:wm,header:header,footer:footer,header-ascent:4mm,footer-descent:5mm)
  counter(page).update(1)
  if named{
    if has(s("approval")){s("approval");next()}
    if has(s("declaration")){s("declaration");next()}
  }
  let title-heading(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:20pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and has(s("acknowledgements")){
    title-heading(if en{[Acknowledgments]}else{zh([誌謝],kind:"emph")},listed:false)
    s("acknowledgements")
    next()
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
    zh({title-heading([摘　要],listed:false);zabs
      let keys=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      if has(keys){parbreak();[關鍵詞：#keys]}
    })
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    text-en({title-heading([Abstract],listed:false);eabs
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{parbreak();[Keywords: #keys.join(", ")]}
    })
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目錄],kind:"emph")},listed:false)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if e.body()==[論文提要內容：]{zh([中文論文提要])}else if e.body()==[Abstract:]{if en{[English Abstract]}else{zh([英文論文提要])}}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:2)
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
  listing(if en{[List of Figures]}else{zh([圖目錄],kind:"emph")},figure.where(kind:image,outlined:true))
  listing(if en{[List of Tables]}else{zh([表目錄],kind:"emph")},figure.where(kind:table,outlined:true))
  if has(s("symbols")){title-heading(if en{[List of Symbols]}else{[符號說明]});s("symbols");next()}
  set page(numbering:"1")
  folios.update("1")
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,text(size:12pt,c)))
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set align(center)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
  show heading:set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:20pt,weight:"bold")
  show heading.where(level:2):set text(size:16pt,weight:"bold")
  show heading.where(level:3):set text(size:14pt,weight:"bold")
  show heading.where(level:4):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set align(if en{left}else{center})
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
        counter(math.equation).update(0)
        markers.join()
        hd
      }
      content.join()
    }
  }
  let refs=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if has(manual) or refs.len()>0{
    next()
    title-heading(if en{[References]}else{zh([參考文獻],kind:"emph")})
    if has(manual){clean(manual)}
    {
      for (flag,title) in ((true,if en{[Chinese Sources]}else{[一、中文部分]}),(false,if en{[English Sources]}else{[二、英文部分]})){
        let group=refs.filter(e=>e.lang.starts-with("zh")==flag)
        if group.len()>0{
          block(width:100%,sticky:true,above:lead,below:lead,title)
          oni-bib-default(mode:"hanging",entries:group,leading:lead,entry-spacing:lead,hanging-indent:4em)
        }
      }
    }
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

}
