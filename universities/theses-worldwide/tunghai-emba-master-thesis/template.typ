#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let doctor=false
  
  
  let mode=g("output-mode",d:"electronic")
  let printing=mode!="electronic"
  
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
  set page(paper:"a4",margin:25mm,numbering:none)
  let cover()={
    set text(font:zh-kai,size:22pt,lang:"zh",region:"TW")
    let cl(c,size:22pt,bold:false)=center-line(c,size:size,bold:bold,line-lead:6pt)
    cl([東海大學高階經營管理碩士在職專班],bold:true)
    cl([碩士學位論文],bold:true)
    v(1fr)
    cl(zh-title,size:20pt,bold:true)
    if has(g("subtitle-zh")){cl(g("subtitle-zh"),size:19pt,bold:true)}
    if has(en-title){v(12pt);text-en(cl(en-title,size:16pt))}
    v(1.4fr)
    if named{
      grid(columns:(.7fr,auto,2fr,.7fr),align:left+top,column-gutter:7pt,row-gutter:12pt,
        [],[指導教授：],zh-advisor,[],
        [],[研 究 生：],[#zh-name 撰],[])
    }
    v(1fr)
    cl(roc)
  }
  if printing{cover();next();v(1pt);next()}
  set page(background:wm)
  cover()
  next()
  set page(background:none,margin:(left:35mm,right:25mm,top:25mm,bottom:25mm))
  if named and has(s("approval")){s("approval");next()}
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
  set page(numbering:"i",number-align:center,footer-descent:5mm)
  counter(page).update(1)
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
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      [論文名稱：#zh-title]
      parbreak()
      [校所名稱：東海大學高階經營管理碩士在職專班（研究所）]
      parbreak()
      [畢業時間：#if valid{[#dates.first() 年 #dates.last() 月]}else{date}]
      parbreak()
      if named{grid(columns:(1fr,1fr),align:left+top,column-gutter:10pt,[研究生：#zh-name],[指導教授：#zh-advisor])}
      v(lead)
      show heading:set text(size:12pt,weight:"regular")
      show heading:set block(above:lead,below:lead,sticky:true)
      heading(level:1,numbering:none,outlined:false,[論文摘要：])
      zabs
      let keys=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      if has(keys){parbreak();[關鍵詞：#keys]}
    })
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    text-en({
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      [Title of Thesis: #en-title]
      parbreak()
      [Name of Institute: Tunghai University Executive Master of Business Administration Program]
      parbreak()
      [Graduation Time: #if valid{[#dates.last() / #dates.first()]}else{date}]
      parbreak()
      if named{grid(columns:(1fr,1fr),align:left+top,column-gutter:10pt,[Student Name: #en-name],[Advisor Name: #en-advisor])}
      v(lead)
      show heading:set text(size:12pt,weight:"regular")
      show heading:set block(above:lead,below:lead,sticky:true)
      heading(level:1,numbering:none,outlined:false,[Abstract:])
      eabs
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{parbreak();[Key words: #keys.join(", ")]}
    })
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目次],kind:"emph")},listed:false)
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
  listing(if en{[List of Tables]}else{zh([表次],kind:"emph")},figure.where(kind:table,outlined:true))
  listing(if en{[List of Figures]}else{zh([圖次],kind:"emph")},figure.where(kind:image,outlined:true))
  set page(numbering:"1",number-align:center,footer-descent:5mm)
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  let repeated(page, last) = if page > 0 {
    context {
      let f = query(selector(figure.where(kind: table)).before(here())).last(default: none)
      if f != none and f.caption != none {
        let n = f.caption.counter.at(f.location()).first()
        let mark = if en {
          [(Continued#if last > 1 { [ #page] })]
        } else {
          [（續#if last > 1 { page }）]
        }
        block(width: 100%, align(center, [#f.supplement #numbering(f.numbering, n) #f.caption.body #box(mark)]))
      }
    }
  }
  show: oni-academic-defaults.with(continued: repeated)
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set align(center)
  set table(align:left+top,stroke:(_,y)=>if y==0{(top:.7pt,bottom:.5pt)})
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show quote.where(block:true):q=>block(inset:(left:3em),above:lead,below:lead,q.body)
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
    else{numbering(("一、","（一）","1.","（1）","A.","a.").at(calc.min(n.len()-3,5)),n.last())}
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
  let refs=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if has(manual) or refs.len()>0{
    next()
    title-heading(if en{[References]}else{zh([參考文獻],kind:"emph")})
    if has(manual){clean(manual)}
    {
      for (flag,title) in ((true,if en{[Chinese Sources]}else{[一、中文文獻]}),(false,if en{[English Sources]}else{[二、英文文獻]})){
        let group=refs.filter(e=>e.lang.starts-with("zh")==flag)
        if group.len()>0{
          block(width:100%,sticky:true,above:lead,below:lead,strong(title))
          let numbered=group.enumerate().map(((i,e))=>(..e,label:[#(i+1).]))
          oni-bib-default(mode:"grid",entries:numbered,leading:lead,entry-spacing:lead)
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
