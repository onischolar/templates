#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let ok(x)=x not in (none,[],[ ],"",())
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let units=authors.map(a=>a.affiliation_list).flatten().filter(u=>ok(u.name)).dedup(key:u=>u.name)
  let all=authors.map(a=>a.affiliation_list).flatten()
  let no(u)=str(units.position(x=>x.name==u.name)+1)
  let english(u)=all.find(x=>x.name==u.name and ok(x.at("name_en",default:none)))
  let names(en:false)=authors.filter(a=>not en or ok(a.at("name_en",default:none))).map(a=>{
    let ids=a.affiliation_list.filter(u=>ok(u.name)).dedup(key:u=>u.name).map(no)
    [#if en{a.name_en}else{a.name}#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }).join(if en{", "}else{"，"})
  let affiliations(en:false)=units.filter(u=>not en or english(u)!=none).map(u=>[
    #if units.len()>1{[#no(u). ]}#if en{english(u).name_en}else{u.name}
  ]).join("; ")
  let row(c,size:9pt,pitch:13pt,font:zh-serif,weight:"regular",style:"normal",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,top:72pt,bottom:72pt),
    numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:18pt,spacing:18pt,justify:true)
  set par.line(numbering:"1",number-clearance:12pt) if meta.at("line_numbers",default:true)
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set footnote.entry(indent:0pt,gap:2pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let contact=if ok(g("corresponding")){g("corresponding")}else{
    authors.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if ok(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")
  }
  let notes=(
    if named and ok(g("funding")){[基金项目：#g("funding")]},
    if named and ok(contact){[\*通信作者：#contact]},
    if named and ok(g("author_bio")){[第一作者介绍：#g("author_bio")]},
    if ok(g("received_date")) or ok(g("revised_date")){[#if ok(g("received_date")){[收稿日期：#g("received_date") ]}#if ok(g("revised_date")){[修回日期：#g("revised_date")]}]}
  ).filter(ok)
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],size:22pt,pitch:28pt,weight:"bold",pos:center,below:22pt,sticky:true)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{row(names(),size:14pt,pitch:19pt,font:zh-fangsong,pos:center,below:18pt,sticky:true)}
  if units.len()>0{row([#affiliations()],size:7.5pt,pitch:12pt,pos:center,below:17pt,sticky:true)}
  if ok(s("abstract")){row([#strong[摘 要：]#s("abstract")],above:3pt,below:8pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],below:8pt)}
  if ok(g("classification")) or ok(g("document_code")) or ok(g("article_number")){
    row([#if ok(g("classification")){[#strong[中图分类号：]#g("classification") ]}#if ok(g("document_code")){[#strong[文献标识码：]#g("document_code") ]}#if ok(g("article_number")){[#strong[文章编号：]#g("article_number")]}],below:8pt)
  }
  if ok(g("title_en")){row(g("title_en"),size:14pt,pitch:20pt,font:latin-serif,weight:"bold",pos:center,above:8pt,below:8pt,sticky:true)}
  if authors.any(a=>ok(a.at("name_en",default:none))){row(names(en:true),size:10.5pt,pitch:15pt,font:latin-serif,pos:center,below:4pt,sticky:true)}
  if units.any(u=>english(u)!=none){row([#affiliations(en:true)],size:7.5pt,pitch:12pt,font:latin-serif,style:"normal",pos:center,below:8pt,sticky:true)}
  if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,below:8pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,below:10pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:18pt,spacing:18pt)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure:set block(above:10pt,below:10pt)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:center+top,inset:(x:3pt,y:2pt))
  show table:set text(font:zh-serif,size:7.5pt,weight:"regular")
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if ok(s("body")){
    show heading.where(level:1):h=>if h.body in ([引言],[前言],[绪论],[Introduction]){counter(heading).update(0)}else{h}
    s("body")
  }
  if ok(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if named and ok(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if ok(s("bibliography")){
    block(sticky:true,above:10pt,below:8pt)[#text(size:10.5pt,weight:"bold")[参 考 文 献]]
    let corrected=g("reference_override").split("\n").map(l=>l.split("｜")).filter(l=>l.len()==2 and ok(l.last()))
    let base=slots.at("bib_entries",default:())
    let numeric=base.any(e=>e.label!=none)
    let entries=if numeric{base}else{base.sorted(key:e=>e.order)}
    if entries.len()>0{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:6pt)
      let grouped=if numeric{entries}else{entries.filter(e=>e.lang!="zh")+entries.filter(e=>e.lang=="zh")}
      let actual=grouped.map(e=>{
        let o=corrected.find(l=>l.first()==e.key)
        if o!=none{e.insert("body",text(o.last()))}
        e
      })
      oni-bib-default(mode:"hanging",entries:actual,leading:6pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:6pt)}
  }
  if ok(s("other")){s("other")}
}
