#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let doctor=g("degree-type",d:"master")=="doctor"
  let zh-degree=if doctor{"博士學位論文"}else{"碩士學位論文"}
  let en-degree=if doctor{"Doctoral Dissertation"}else{"Master’s Thesis"}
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
  let fs=12pt
  let lead=if en{8.7pt}else{1.8pt}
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
  set page(paper:"a4",margin:30mm,numbering:none)
  let both=g("title-pages",d:"auto")=="both"
  let titlepage(english:false)={
    if english{
      text-en(center-line([National Chung Hsing University],size:20pt))
      text-en(center-line(en-dept,size:20pt))
      text-en(center-line(en-degree,size:20pt))
    }else{
      zh(center-line([國立中興大學#zh-dept],size:20pt),kind:"emph")
      zh(center-line(zh-degree,size:20pt),kind:"emph")
    }
    v(1fr)
    if english{
      text-en(center-line(en-title,size:20pt))
      if has(zh-title){zh(center-line(zh-title,size:20pt),kind:"emph")}
    }else{
      zh(center-line(zh-title,size:20pt),kind:"emph")
      text-en(center-line(en-title,size:20pt))
    }
    v(1.2fr)
    if named{
      if english{
        text-en(center-line([Advisor: #en-advisor],size:20pt))
        text-en(center-line([Graduate Student: #en-name],size:20pt))
      }else{
        zh(center-line([指導教授：#zh-advisor#if has(en-advisor){[ #en-advisor]}],size:20pt),kind:"emph")
        zh(center-line([研 究 生：#zh-name#if has(en-name){[ #en-name]}],size:20pt),kind:"emph")
      }
      v(0.6fr)
    }
    if english{text-en(center-line(g("submission-en"),size:20pt))}else{zh(center-line(g("submission-roc"),size:20pt),kind:"emph")}
  }
  if printing{
    titlepage()
    next()
    v(1pt)
    pagebreak(weak:false)
    titlepage()
    next()
    if en or both{titlepage(english:true);next()}
  }else{
    if not en or both{titlepage();next()}
    if en or both{titlepage(english:true);next()}
  }
  if named and has(s("approval")){s("approval");next()}
  if printing and named and has(s("authorization")){s("authorization");next()}
  let pre-title(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:16pt,weight:"regular")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and has(s("acknowledgements")){
    pre-title(if en{[Acknowledgements]}else{zh([誌謝辭],kind:"emph")},listed:false)
    s("acknowledgements")
    next()
  }
  set page(numbering:"i",number-align:center,footer-descent:5.77mm)
  counter(page).update(1)
  let title-heading(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:16pt,weight:"regular")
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
      title-heading(zh([摘要],kind:"emph"),listed:false)
      zabs
      parbreak()
      let kw=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      if has(kw){clean([#strong[關鍵詞：]#kw])}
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
    title-heading(if en{[Table of Contents]}else{zh([目次])},listed:false)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if not en and e.body()==[Abstract]{zh([英文摘要])}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:4)
    next()
  }
  let one-list(c,target)=context if query(target).len()>0{
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,link(e.element.location(),
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
      [#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    if c!=none{title-heading(c,listed:false)}
    outline(title:none,target:target)
  }
  context{
    let tables=figure.where(kind:table,outlined:true)
    let figures=figure.where(kind:image,outlined:true)
    let n=query(tables).len()+query(figures).len()
    if n>10{
      if query(tables).len()>0{one-list(if en{[List of Tables]}else{[表目次]},tables);next()}
      if query(figures).len()>0{one-list(if en{[List of Figures]}else{[圖目次]},figures);next()}
    }else if n>0{
      title-heading(if en{[List of Tables and Figures]}else{[圖表目次]},listed:false)
      one-list(if en{[Tables]}else{[表]},tables)
      one-list(if en{[Figures]}else{[圖]},figures)
      next()
    }
  }
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:"1",gap:calc.max(lead,4.5pt))
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:calc.max(lead,4.5pt),below:calc.max(lead,4.5pt))
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set align(center)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(above:lead,below:15.6pt,sticky:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if not en and g("heading-style",d:"chinese")=="chinese"{
      if n.len()==1{numbering("一、",n.last())}
      else if n.len()==2{numbering("（一）",n.last())}
      else if n.len()==3{numbering("1.",n.last())}
      else if n.len()==4{numbering("(1)",n.last())}
      else{numbering("1",n.last())}
    }else{numbering("1.1.",..n)}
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
        counter(footnote).update(0)
        markers.join()
        hd
      }
      content.join()
    }
  }
  let entries=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual",default:none)
  if has(manual) or entries.len()>0{
    next()
    title-heading(if en{[References]}else{zh([參考書目])})
    if has(manual){clean(manual)}
    if entries.len()>0{
      let group(e)=if e.type in ("book","chapter","entry","entry-encyclopedia","entry-dictionary"){0}else if e.type=="article-journal"{1}else if e.type in ("webpage","post","post-weblog","dataset","software"){2}else{3}
      for flag in (true,false){
        let lang-entries=entries.filter(e=>e.lang.starts-with("zh")==flag)
        if lang-entries.len()>0{
          block(width:100%,sticky:true,above:calc.max(lead,5pt),below:calc.max(lead,3pt),text(size:14pt,weight:"bold",if flag{[中文部分]}else if en{[Western References]}else{[西文部分]}))
          for (i,t) in (if flag{([圖書],[期刊論文],[網路資源],[其他])}else{([Books],[Journal Articles],[Electronic Resources],[Others])}).enumerate(){
            let matching=lang-entries.filter(e=>group(e)==i)
            if matching.len()>0{
              block(width:100%,sticky:true,above:calc.max(lead,4pt),below:calc.max(lead,3pt),strong(t))
              oni-bib-default(mode:"hanging",entries:matching,leading:lead,entry-spacing:lead,hanging-indent:2em)
            }
          }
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
