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
  let fs=12pt
  let lead=8.7pt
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
  let wm=if has(s("watermark")){
    show figure:set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    align(center+horizon,s("watermark"))
  }else{none}
  let acad=if valid{int(dates.first()) - 1911 - (if int(dates.last()) < 8{1}else{0})}else{0}
  let term=if valid and int(dates.last())>=2 and int(dates.last()) < 8{2}else{1}
  let degree-name=g("degree-conferred",d:if doctor{"Doctor of Philosophy"}else{"Master’s degree"})
  set page(paper:"a4",margin:25.4mm,numbering:none,background:none)
  let cover()={
    let cl(c,size:20pt,bold:false)=center-line(c,size:size,bold:bold,line-lead:6pt)
    zh(cl([淡江大學#zh-dept]),kind:"emph")
    zh(cl(zh-degree),kind:"emph")
    v(.8fr)
    if named{zh(cl([指導教授：#zh-advisor]),kind:"emph")}
    v(1fr)
    zh(cl(zh-title,size:20pt,bold:true),kind:"emph")
    if has(en-title){text-en(cl(en-title,size:18pt))}
    v(2.5fr)
    if named{zh(cl([研究生：#zh-name 撰]),kind:"emph")}
    zh(cl(roc),kind:"emph")
  }
  if printing{cover();next()}
  cover()
  next()
  if printing and named{
    if has(s("authorization")){s("authorization");next()}
    if has(s("approval")){s("approval");next()}
  }
  set page(numbering:"i",number-align:center,footer-descent:6mm)
  counter(page).update(1)
  let title-heading(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:20pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and has(s("acknowledgements")){
    title-heading(if en{[Acknowledgments]}else{zh([謝辭],kind:"emph")})
    s("acknowledgements")
    next()
  }
  let pages()=context{
    let last=query(<tku-last>).first(default:none)
    if last!=none{counter(page).at(last.location()).first()}
  }
  let form-label(c,size:16pt)={
    show heading:set text(size:size,weight:"regular")
    show heading:set block(above:0pt,below:0pt,sticky:true)
    show heading:set align(left)
    show heading:set par(first-line-indent:0pt,justify:false)
    heading(level:1,numbering:none,c)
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
    set page(margin:(top:61pt,left:87pt,right:35pt,bottom:14pt),background:wm,footer-descent:2pt)
    zh({
      set text(size:16pt)
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      let fields={
        grid(columns:(1fr,auto),align:left+top,column-gutter:8pt,[論文名稱：#zh-title],[頁數：#pages()])
        [校系(所)組別：淡江大學 #zh-dept]
        parbreak()
        [畢業時間及提要別：#(if acad>0{str(acad)}else{""}) 學年度第 #term 學期 #if doctor{[博士]}else{[碩士]}學位論文提要]
        parbreak()
        if named{grid(columns:(1fr,1fr),align:left+top,column-gutter:8pt,[研究生：#zh-name],[指導教授：#zh-advisor])}
        form-label([論文提要內容：])
        zabs
      }
      let keys=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      let keyline=[關鍵字：#keys]
      context {
        let fits=measure(fields,width:470pt).height+measure(keyline,width:470pt).height < 692pt
        block(width:100%,height:if fits{711pt}else{auto},breakable:true,stroke:.72pt,inset:3pt,{
          fields
          if fits{v(1fr)}else{v(8.7pt)}
          keyline
        })
      }
      block(width:100%,above:0pt,below:0pt,{
        set text(size:12pt)
        set par(leading:2pt,spacing:0pt,first-line-indent:0pt,justify:false)
        text(fill:red,[＊依本校個人資料管理規範，本表單各項個人資料僅作為業務處理使用，並於保存期限屆滿後，逕行銷毀。])
        linebreak()
        align(right,[表單編號：ATRX-Q03-001-FM030-03])
      })
    },kind:"emph")
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    set page(margin:(top:80pt,left:42pt,right:40pt,bottom:14pt),background:wm,footer-descent:2pt)
    text-en({
      set text(size:14pt)
      set par(first-line-indent:0pt,leading:4.2pt,spacing:4.2pt,justify:false)
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      let fields={
        grid(columns:(1fr,auto),align:left+top,column-gutter:8pt,[Title of Thesis: #en-title],[Total pages: #pages()])
        v(36pt)
        [Key words: #keys.join(", ")]
        v(18pt)
        [Name of Institute: #en-dept]
        v(18pt)
        grid(columns:(1fr,1fr),align:left+top,column-gutter:8pt,[Graduate date: #western],[Degree conferred: #degree-name])
        v(18pt)
        if named{
          grid(columns:(1fr,1fr),align:left+top,column-gutter:8pt,[Name of student: #en-name],[Advisor(s): #en-advisor],[#h(1em)#zh(zh-name)],[#h(1em)#zh(zh-advisor)])
        }
        v(18pt)
        form-label([Abstract:],size:14pt)
        eabs
      }
      context block(width:100%,height:if measure(fields,width:507pt).height < 674pt{686pt}else{auto},breakable:true,stroke:.72pt,inset:3pt,fields)
      text(size:11pt,fill:red,[According to “TKU Personal Information Management Policy Declaration“, the personal information collected on this form is limited to this application only. This form will be destroyed directly over the deadline of reservations.])
      align(right,zh(text(size:12pt,[表單編號：ATRX-Q03-001-FM031-04])))
    })
    next()
  }
  set page(margin:25.4mm,background:wm,footer-descent:6mm)
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目次],kind:"emph")},listed:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if e.body()==[論文提要內容：]{zh([中文論文提要])}else if e.body()==[Abstract:]{if en{[English Abstract]}else{zh([英文論文提要])}}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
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
  [#metadata(none) <tku-last>]
  if printing{
    next()
    set page(numbering:none,background:none)
    v(1pt)
  }
}
