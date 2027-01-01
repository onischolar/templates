#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:page-footnotes("①"))
  set footnote.entry(separator:line(length:30%,stroke:.45pt),clearance:6pt,gap:2pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let line(c,size:10.5pt,font:zh-serif,weight:"regular",a:left,leading:3pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,below:below,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:a==left)
      align(a,c)
    })
  }
  let sect(label,key)=if has(s(key)){line([#strong(label) #s(key)])}
  let names()=authors.map(a=>{
    let n=a.name
    if n.clusters().len()==2{n.clusters().join("　　")}else{n}
  }).join("　")
  let identity()={
    let rows=authors.map(a=>{
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let info=units+("department","position","degree","location","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      [#a.name#if info.len()>0{[，#info.join("，")]}]
    })
    let bits=rows+((if has(s("author-bio")){[作者简介：#s("author-bio")]}else{none}),).filter(has)
    bits.join(linebreak())
  }
  let funding()=if named{
    if has(s("funding")){[基金项目：#s("funding")]}
  }
  let title()={
    line(meta.title,size:18pt,font:zh-serif,weight:"bold",a:center,leading:5pt,below:8pt,sticky:true)
    if named and authors.len()>0{
      line([#authors.map(a=>a.name).join("，")#if has(identity()) or has(funding()){footnote(numbering:n=>[],[#identity()#if has(funding()){linebreak();funding()}])}],size:15pt,font:zh-kai,a:center,below:8pt)
      let units=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(u=>u.name).filter(has).dedup()
      if units.len()>0{line(units.join("；"),a:center)}
    }else if named and (has(identity()) or has(funding())){line([#identity() #funding()])}
    if has(s("abstract")){line([#strong[摘要：]#s("abstract")],font:zh-kai,leading:0pt)}
    if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")],font:zh-kai,leading:0pt)}
  }
  let author-tail()=if named{
    for a in authors{
      let details=("address","postal_code","phone","email").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0{line([#a.name：#details.join("；")])}
    }
    sect([联系方式：],"contact-details")
    sect([致谢：],"acknowledgements")
  }
  let english()={
    line(f("title_en"),size:14pt,font:latin-serif,weight:"bold",a:center,sticky:true)
    if named{
      let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
      if en.len()>0{line(en.join(", "),font:latin-serif,a:center)}
      let units=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(u=>u.at("name_en",default:"")).filter(has).dedup()
      if units.len()>0{line(units.join("; "),font:latin-serif,a:center)}
    }
    if has(s("abstract-en")){line([#strong[Abstract:] #s("abstract-en")],font:latin-serif,leading:2pt)}
    if meta.keywords_en_list.len()>0{line([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,leading:2pt)}
  }
  if mode=="title"{title();english();author-tail();return}
  title();english()

  set heading(numbering:(..ns)=>{
    let v=ns.pos()
    if v.len()==1{numbering("一、",v.last())}
    else if v.len()==2{numbering("（一）",v.last())}
    else if v.len()==3{numbering("1、",v.last())}
    else{numbering("（1）",v.last())}
  })
  show heading:set block(width:100%,above:10pt,below:8pt,sticky:true)
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:2em,leading:6pt,spacing:6pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(inset:4pt,align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:l=>if l.dest in targets{l.body}else{l}
  if has(s("body")){s("body")}
  s("figures");s("tables")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if has(s("notes")){line(s("notes"))}
  let manual=s("bib_manual")
  if has(manual){line([补充引注#footnote(manual)])}
  if has(s("supplement")){heading(numbering:none)[补充材料];s("supplement")}
  author-tail()
}
