#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let invited=p("invited",default:"regular")=="invited"
  let authors=if not named{()}else if invited{meta.authors}else{meta.authors.slice(0,calc.min(1,meta.authors.len()))}
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  let lead=5.25pt
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:lead,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:20pt,where:center,above:8pt,below:8pt,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],font:zh-kai,size:16pt,where:center,below:10pt,sticky:true)}
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[内容提要：]#s("abstract")],font:zh-fangsong)
  }
  if meta.keywords_list.len()>0{
    row([#strong[关键词：]#meta.keywords_list.join("　")])
  }
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]}#if has(p("document_code")){[　#strong[文献标识码：]#p("document_code")]}])
  }
  if has(p("title_en")){
    row([#strong[Title: ]#p("title_en")],font:latin-serif,above:6pt,sticky:true)
  }
  if has(s("abstract-en")){
    row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)
  }
  if meta.keywords_en_list.len()>0{
    row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],font:latin-serif)
  }
  v(10pt)
  set heading(numbering:none,supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  show heading.where(level:2):set align(left)
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  }
  show quote.where(block:true):it=>block(inset:(left:2em),above:15.75pt,below:15.75pt,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    [#h(2em)#it.body]
    if it.attribution!=none{align(right,[— #it.attribution])}
  })
  show figure.where(kind:image):set figure(numbering:"1",supplement:[图])
  show figure.where(kind:table):set figure(numbering:"1",supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.35em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if named and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献［Works Cited］],size:11pt,weight:"bold",where:center,above:10pt,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:2em)
    }else{
      let entries=slots.bib_entries.sorted(key:e=>(if e.at("lang",default:"")=="zh"{1}else{0},e.at("order",default:e.index)))
      oni-bib-default(mode:"hanging",entries:entries,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:2em)
    }
  }
  if has(s("appendix")){
    heading(outlined:false,numbering:none)[附录]
    s("appendix")
  }
  if named and (has(p("funding1")) or has(p("funding2"))){
    row([#strong[基金项目：]#(p("funding1"),p("funding2")).filter(has).join("；")],above:10pt)
  }
  if named and (authors.len()>0 or has(p("author_bio")) or has(s("author-note"))){
    let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
    let emails=authors.map(a=>a.at("email",default:none)).filter(has).dedup()
    row([#strong[作者简介：] #authors.map(a=>a.name).join("、")#if units.len()>0{[，#units.join("；")]}#if emails.len()>0{[，#emails.join("；")]}#if has(p("author_bio")){[。#p("author_bio")]}],above:10pt)
    if not invited and meta.authors.len()>1{row([本刊非约稿仅收独署。另列作者（供核对，非投稿署名）：#meta.authors.slice(1).map(a=>a.name).join("、")])}
    if has(s("author-note")){s("author-note")}
    if has(p("contact_address")){row([#strong[通信地址：]#p("contact_address")])}
  }
}
