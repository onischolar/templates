#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA.csl")
  let emit-auto = other-style and slots.bib_entries.len()>0
  show: oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let row(c,size:10.5pt,pitch:19pt,font:zh-serif,where:left,weight:"regular",
    above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  row(meta.title,font:zh-strong,size:20pt,pitch:28pt,weight:"bold",where:center,
    below:16pt,sticky:true)
  row(au.map(a=>a.name).join("　"),size:12pt,where:center,below:12pt,sticky:true)
  if has(s("abstract")){row([#text(font:zh-strong)[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])
  }
  let bios=au.map(a=>{
    let u=a.affiliation_list.map(x=>x.name).filter(has).dedup()
    let v=(u.join("、"),a.at("biography",default:"")).filter(has)
    if v.len()>0{[#a.name，#v.join("，")]}
  }).filter(has)
  if named and (has(g("bio")) or bios.len()>0){
    row([#text(font:zh-strong)[作者简介：]#if has(g("bio")){g("bio")}else{bios.join("；")}])
  }
  if named and has(g("funding")){row([#text(font:zh-strong)[基金项目：]#g("funding")])}
  if has(g("doi")){row([DOI: #g("doi")],font:latin-serif)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  // Current 2026 published instructions use page-local round parentheses, not the old 2023 circled numbers.
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if not other-style and it.dest in targets{it.body}else{it}
  set footnote(numbering:n=>context{
    let all=query(footnote)
    let mark=all.find(f=>counter(footnote).at(f.location()).first()==n)
    let pg=if mark!=none{mark.location().page()}else{here().page()}
    let ns=all.filter(f=>f.location().page()==pg)
    let start=if ns.len()>0{counter(footnote).at(ns.first().location()).first()}else{n}
    numbering("(1)",calc.max(1,n - start + 1))
  })
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:12pt,gap:4pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:14pt,below:14pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  let manual=s("bib_manual")
  if emit-auto{parbreak();slots.at("bibliography",default:none)}else if has(manual){footnote(manual)}
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(g("title_en"),font:latin-serif,size:14pt,pitch:21pt,weight:"bold",where:center,
      above:14pt,below:10pt,sticky:true)
    row(au.map(a=>a.at("name_en",default:"")).filter(has).join(", "),font:latin-serif,where:center,below:8pt)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)
    }
  }
  if named and has(g("author_contact")){row([联系方式：#g("author_contact")],above:12pt)}
}
