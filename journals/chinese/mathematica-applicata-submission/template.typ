#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let p(k,default:"")=meta.at(k,default:default)
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:[])}else{slots.at(k,default:[])}
  let has(x)=x not in (none,"",[],[ ])
  let en=meta.lang_code=="en"
  let L(c,e)=if en{e}else{c}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(a=>a.name).filter(has).dedup()
  let unit-en(u)={
    let match=entries.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if match==none{none}else{match.name_en}
  }
  let author(a,english:false,primary:false)={
    let label=if english and has(a.at("name_en",default:none)){a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#label#if primary and english and has(a.at("name_en",default:none)) and a.name!=a.name_en{[(#a.name)]}#if ids.len()>0 and units.len()>1{super(ids.join(","))}]
  }
  let names(english:false,primary:false)=authors.filter(a=>primary or not english or has(a.at("name_en",default:none))).map(a=>author(a,english:english,primary:primary)).join(if english{", "}else{"，"})
  let units-line(english:false,primary:false)=units.enumerate().filter(((i,u))=>not english or primary or has(unit-en(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if english and has(unit-en(u)){unit-en(u)}else{u}]).join("; ")
  let short=p("running_title",default:meta.title)
  let lead=4.5pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:if en{latin-serif}else{zh-serif},lang:L("zh","en"),size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:72pt,right:98pt,top:145pt,bottom:64pt),numbering:none,header-ascent:12pt,header:context{
    let n=counter(page).get().first()
    if n>1{
      set text(font:if en{latin-serif}else{zh-serif},size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      let head=if calc.even(n){[ #n #h(1fr)#L("应　用　数　学","MATHEMATICA APPLICATA")#h(1fr)#p("year") ]}else{[ #if has(p("volume_issue")){p("volume_issue")} #h(1fr)#if named and authors.len()>0{[#if en and has(authors.first().at("name_en",default:none)){authors.first().name_en}else{authors.first().name}#if authors.len()>1{L("等"," et al.")}：]}#short #h(1fr) #n ]}
      block(width:100%,head)
      line(length:100%,stroke:.4pt)
    }
  })
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:10.5pt,font:if en{latin-serif}else{zh-serif},weight:"regular",where:left,above:0pt,below:lead,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
    align(where,c)
  })
  place(top+left,dy:-25pt,block({
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    text(font:zh-sans)[应　用　数　学]
    linebreak()
    text(font:latin-serif)[MATHEMATICA APPLICATA]
    if has(p("volume_issue")) or has(p("year")){linebreak();text(font:latin-serif)[#p("year") #p("volume_issue")]}
  }))
  v(29pt)
  let notes=()
  if has(p("received")){notes.push([#strong(L("收稿日期：","Received date: "))#p("received")])}
  if named and has(p("funding")){notes.push([#strong(L("基金项目：","Foundation item: "))#p("funding")])}
  if named and has(p("author_bio")){notes.push([#strong(L("作者简介：","Biography: "))#p("author_bio")])}
  let emails=authors.map(a=>a.at("email",default:none)).filter(has).dedup()
  if named and (has(p("contact")) or emails.len()>0){notes.push([#strong(L("联系方式：","Contact: "))#p("contact") #emails.join("; ")])}
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],size:22pt,font:if en{latin-serif}else{zh-sans},weight:if en{"bold"}else{"regular"},where:center,below:13pt,sticky:true)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{row(names(english:en,primary:true),size:12pt,font:if en{latin-serif}else{zh-fangsong},where:center)}
  if units.len()>0{row([( #if en{emph(units-line(english:true,primary:true))}else{units-line()} )],font:if en{latin-serif}else{zh-kai},where:center,below:14pt)}
  block(inset:(x:28pt),{
    let ab=s("abstract")
    if has(ab){row([#text(font:if en{latin-serif}else{zh-sans},weight:"bold")[#L("摘要：","Abstract: ")]#ab],font:if en{latin-serif}else{zh-kai},size:if en{9pt}else{10.5pt},below:0pt)}
    if both-zh{row([另填的中文摘要仍保留在原稿，请合并至主摘要后提交。],font:zh-serif,size:10.5pt)}
    let main-kws=if en and meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
    if main-kws.len()>0{row([#strong(L("关键词：","Key words: "))#main-kws.join("; ")],size:if en{9pt}else{10.5pt},below:0pt)}
    let clc=if has(p("clc")){[#strong(L("中图分类号：","CLC Number: "))#p("clc")]}else{[]}
    let ams=if has(p("ams")){[#strong(L("AMS(2010)主题分类：","AMS(2010) Subject Classification: "))#p("ams")]}else{[]}
    if has(clc) or has(ams){grid(columns:(1fr,1.5fr),align:left+top,column-gutter:8pt,clc,ams)}
    let doc=if has(p("document_code")){[#strong(L("文献标识码：","Document code: "))#p("document_code")]}else{[]}
    let art=if has(p("article_id")){[#strong(L("文章编号：","Article ID: "))#p("article_id")]}else{[]}
    if has(doc) or has(art){grid(columns:(1fr,1.5fr),align:left+top,column-gutter:8pt,doc,art)}
  })
  v(14pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,font:if en{latin-serif}else{zh-strong},weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set heading(numbering:"1.")
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  let n(n)={
    let h=counter(heading).get().first()
    if h==0{str(n)}else{[#h.#n]}
  }
  show figure.where(kind:image):set figure(numbering:n,supplement:L([图],[Fig.]))
  show figure.where(kind:table):set figure(numbering:n,supplement:L([表],[Tab.]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.25em))
  show figure.caption:set text(size:9pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:x=>[(#n(x))],supplement:L([式],[Equation]))
  let envs=("theorem","lemma","proposition","corollary","definition","example","remark","algorithm")
  show figure.where(kind:"theorem"):set figure(numbering:n)
  show figure.where(kind:"lemma"):set figure(numbering:n)
  show figure.where(kind:"proposition"):set figure(numbering:n)
  show figure.where(kind:"corollary"):set figure(numbering:n)
  show figure.where(kind:"definition"):set figure(numbering:n)
  show figure.where(kind:"example"):set figure(numbering:n)
  show figure.where(kind:"remark"):set figure(numbering:n)
  show figure.where(kind:"algorithm"):set figure(numbering:n)
  let body=s("body")
  let children=if body.has("children"){body.children}else{(body,)}
  for it in children{
    if it.func()==heading and it.fields().at("depth",default:it.fields().at("level",default:1))==1 and it.fields().at("outlined",default:true){
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      for k in envs{counter(figure.where(kind:k)).update(0)}
    }
    it
  }
  if named and has(s("acknowledgements")){row([#strong(L("致谢：","Acknowledgements: "))#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row(L("参考文献：","References:"),size:12pt,weight:"bold",above:12pt,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual; parbreak()}
    {oni-bib-default(entries:slots.bib_entries,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(numbering:"A.")
    let an(x)=numbering("A.1",calc.max(counter(heading).get().first(),1),x)
    show figure.where(kind:image):set figure(numbering:an)
    show figure.where(kind:table):set figure(numbering:an)
    set math.equation(numbering:x=>[(#an(x))])
    s("appendix")
  }
  let other-title=if en{p("title_zh")}else{p("title_en")}
  let other-ab=s(if en{"abstract-zh"}else{"abstract-en"})
  let other-kw=if en{p("keywords_zh")}else{meta.keywords_en_list.join("; ")}
  if has(other-title) or has(other-ab) or has(other-kw){
    v(22pt)
    let f=if en{zh-serif}else{latin-serif}
    if has(other-title){row(other-title,size:16pt,font:if en{zh-sans}else{latin-serif},weight:if en{"regular"}else{"bold"},where:center,sticky:true,below:10pt)}
    let nn=names(english:not en)
    if has(nn){row(nn,font:f,size:12pt,where:center)}
    let uu=units-line(english:not en)
    if has(uu){row([( #if en{uu}else{emph(uu)} )],font:f,where:center,below:9pt)}
    if has(other-ab){row([#strong(if en{"摘要："}else{"Abstract: "})#other-ab],font:f)}
    if has(other-kw){row([#strong(if en{"关键词："}else{"Key words: "})#other-kw],font:f)}
  }
}
