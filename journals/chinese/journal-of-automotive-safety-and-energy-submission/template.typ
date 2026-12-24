#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let en=meta.lang_code=="en"
  show:oni-figures.with(
    translated:if en{(image:[图],table:[表])}else{(image:[Fig.],table:[Table])},
    layout:parts=>{
      let captions={parts.words;parts.captions}
      if parts.above{captions;parts.body}else{parts.body;captions}
      if parts.note!=none{block(above:3pt,align(left,text(font:if en{latin-serif}else{zh-serif},size:8pt,parts.note)))}
      parts.footnotes
    }
  )
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let no(u)=str(units.position(v=>v==u)+1)
  let trans(u)=aff.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if en and meta.lang_code=="en" and not has(n){n=a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or meta.lang_code=="en" or trans(u)!=none)).dedup().map(no)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let lines=units.filter(u=>not en or meta.lang_code=="en" or trans(u)!=none).map(u=>[#if units.len()>1{[#no(u). ]}#if en and trans(u)!=none{trans(u).name_en}else{u}])
    if lines.len()>0{[#if en{[(#lines.join("; "))]}else{[（#lines.join("；")）]}]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:27.5mm,numbering:"1",number-align:center)
  set text(font:if en{latin-serif}else{zh-serif},size:if en{10pt}else{10.5pt},lang:if en{"en"}else{"zh"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:if en{0pt}else{(amount:2em,all:true)},leading:if en{2pt}else{7.5pt},spacing:if en{6pt}else{7.5pt},justify:false)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,at:left,size:if en{10pt}else{10.5pt},font:if en{latin-serif}else{zh-serif},bold:false,gap:6pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:if en{2pt}else{calc.max(3pt,18pt-size)},spacing:if en{6pt}else{7.5pt},justify:false)
      align(at,c)
    })
  }
  let details()={
    if not meta.is_blind and (p("received"),p("funding"),p("author_bio"),p("correspondence")).any(has){
      footnote(numbering:_=>[],{
        if has(p("received")){[#if en{[Received: ]}else{[收稿日期：]}#p("received")];parbreak()}
        if has(p("funding")){[#if en{[Supported by: ]}else{[基金项目：]}#p("funding")];parbreak()}
        if has(p("author_bio")){[#if en{[First author: ]}else{[第一作者：]}#p("author_bio")];parbreak()}
        if has(p("correspondence")){[#if en{[Corresponding author: ]}else{[通讯作者：]}#p("correspondence")]}
      })
      counter(footnote).update(0)
    }
  }
  row(meta.title,at:center,size:if en{14pt}else{18pt},font:if en{latin-serif}else{zh-strong},bold:true,gap:9pt,sticky:true)
  if authors.len()>0{
    row([#names(en:en)#details()],at:center,sticky:true)
    row(addresses(en:en),at:center,sticky:true)
  }
  let primary=s("abstract")
  let secondary=s("abstract-en")
  // Abstract-en is the optional explicit English slot; for native English manuscripts the ordinary abstract is English unless both translations are supplied.
  let english=if en and not has(secondary){primary}else{secondary}
  let chinese=if en and not has(secondary){none}else{primary}
  let kw-en=if en and meta.keywords_en_list.len()==0{meta.keywords_list}else{meta.keywords_en_list}
  let kw-zh=if en and meta.keywords_en_list.len()==0{()}else{meta.keywords_list}
  let cn-info()={
    if has(chinese){row([#strong[摘要：]#chinese],font:zh-serif)}
    if kw-zh.len()>0{row([#strong[关键词：]#kw-zh.join("；")],font:zh-serif)}
  }
  let en-info()={
    if has(english){row([#strong[Abstract: ]#english],font:latin-serif)}
    if kw-en.len()>0{row([#strong[Keywords: ]#kw-en.join("; ")],font:latin-serif)}
  }
  if en{
    en-info()
    if has(p("title_zh")){row(p("title_zh"),at:center,size:14pt,font:zh-strong,bold:true,sticky:true)}
    if has(chinese) or kw-zh.len()>0{
      if authors.len()>0 and has(p("title_zh")){row(names(),at:center,font:zh-serif);row(addresses(),at:center,font:zh-serif)}
      cn-info()
    }
  }else{
    cn-info()
    row(p("title_en"),at:center,size:14pt,font:latin-serif,bold:true,sticky:true)
    if has(p("title_en")){
      row(names(en:true),at:center,font:latin-serif,sticky:true)
      row(addresses(en:true),at:center,font:latin-serif,sticky:true)
    }
    en-info()
  }
  if has(p("clc")){row([#if en{[CLC: ]}else{[中图分类号：]}#p("clc")])}
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:if en{2pt}else{7.5pt},spacing:if en{6pt}else{7.5pt},justify:false)
  show heading:set block(above:if en{6pt}else{9pt},below:if en{6pt}else{7.5pt},sticky:true)
  show heading.where(level:1):set text(font:if en{latin-serif}else{zh-serif},size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:if en{latin-serif}else{zh-strong},size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:if en{latin-serif}else{zh-serif},size:10.5pt,weight:"bold")
  show heading:it=>{
    let introduction=it.level==1 and it.body in ([引言],[前言],[Introduction])
    block(width:100%,sticky:true,above:if en{6pt}else{9pt},below:if en{6pt}else{7.5pt},[
      #if it.numbering!=none and not introduction{counter(heading).display(it.numbering);h(1em)}
      #it.body
    ])
    if introduction{counter(heading).update(0)}
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(width:100%,above:8pt,below:8pt)
  show figure.caption:set text(font:latin-sans.slice(0,3)+zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(1em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:if en{[Equation]}else{[式]})
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[#if en{[Acknowledgements: ]}else{[致谢：]}]#s("acknowledgements")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    block(sticky:true,row(strong[#if en{[References]}else{[参考文献]}]))
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:4pt,hanging-indent:2em)}
  }
  if has(s("appendix")){
    heading(numbering:none)[#if en{[Appendix]}else{[附录]}]
    set heading(numbering:none)
    s("appendix")
  }
}
