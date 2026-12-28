#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%A4%96%E5%9B%BD%E6%96%87%E5%AD%A6%E8%AF%84%E8%AE%BA/%E5%A4%96%E5%9B%BD%E6%96%87%E5%AD%A6%E8%AF%84%E8%AE%BA.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(c)=c not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let fs=12pt
  let pitch=18pt
  let lead=pitch - fs
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,top:72pt,bottom:72pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:fs,lang:"zh",top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  show quote.where(block:true):set text(font:zh-fangsong)
  let row(c,font:zh-serif,size:fs,line-height:pitch,weight:"regular",where:left,above:0pt,below:none,sticky:false)=if ok(c){
    block(width:100%,sticky:sticky,above:above,below:if below==none{line-height - size}else{below},align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:line-height - size,spacing:line-height - size,justify:where==left)
      c
    }))
  }
  let hnum(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n. ]}
    else{[（#n）]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:set text(font:zh-serif,size:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  let targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in targets) {l.body}else{l}
  let notes=(
    if named and ok(g("funding")){[#strong[基金项目：]#g("funding")]},
    if ok(g("translated_source")){[原文来自#g("translated_source")]},
  ).filter(x=>x!=none)
  let circ(n)=if n<=20{numbering("①",n)}else{str(n)}
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  row(meta.title,font:zh-serif,size:16pt,line-height:24pt,weight:"bold",where:center,sticky:true)
  if ok(g("subtitle")){row([——#g("subtitle")],size:14pt,line-height:21pt,where:center,sticky:true)}
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  if authors.len()>0{row(authors.map(a=>a.name).join("　　"),where:center,sticky:true)}
  if ok(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if authors.len()>0{
    let bio=if ok(g("author_bio")){g("author_bio")}else{authors.map(a=>[#a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).join("；")]}]).join("；")}
    row([#strong[作者简介：]#bio])
    if ok(g("translator_bio")){row([#strong[译者简介：]#g("translator_bio")])}
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.4em))
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if ok(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let lang = meta.at("lang", default:"zh-CN")
    let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { [本刊採隨文註釋，不列文末參考文獻表。手錄書目仍保留於原稿，請將相關條目移入相應註釋。] }
      else if meta.at("lang_code",default:"zh")=="zh" { [本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。] }
      else { [This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.] }
    block(width:100%,above:5pt,below:5pt,text(notice))
  }
  if named and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  row(g("title_en"),font:latin-serif,size:14pt,line-height:21pt,weight:"bold",where:center,above:12pt,sticky:true)
  let en=authors.filter(a=>ok(a.at("name_en",default:none))).map(a=>a.name_en)
  if en.len()>0{row(en.join("　　"),font:latin-serif,where:center,sticky:true)}
  if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Key Words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
}
