#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let funding=not meta.is_blind and has(get("funding"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:85.1pt),numbering:none)
  set text(font:zh-serif,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:17.2pt,spacing:25pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:9pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let row(c,face:zh-serif,weight:"regular",where:left,gap:7.8pt)=block(width:100%,above:gap,below:gap,{
    set text(font:face,size:14pt,weight:weight)
    set par(first-line-indent:0pt,leading:17.2pt,spacing:17.2pt,justify:where==left)
    align(where,c)
  })
  row([#meta.title#if funding{footnote(numbering:"*",[基金项目：#get("funding")])}],weight:"bold",where:center,gap:13pt)
  if has(get("subtitle")){row([——#get("subtitle")],where:center)}
  if has(slot("abstract")){row([#strong[摘要：]#slot("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(get("title_en")){row(get("title_en"),face:latin-serif,weight:"bold",where:center)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
  let number-heading(..nums)={
    let a=nums.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n.]}
    else{[（#n）]}
  }
  set heading(numbering:number-heading,supplement:none)
  show heading:set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:17.2pt,justify:false)
  show heading:set block(above:17.2pt,below:17.2pt,sticky:true)
  show heading:h=>if h.level==1{align(center,h)}else{align(left,block(inset:(left:2em),h))}
  set footnote(numbering:n=>{
    let notes=query(footnote)
    let f=notes.at(n - 1,default:none)
    let i=if f==none{n}else{
      notes.slice(if funding{1}else{0},n).filter(x=>x.location().page()==f.location().page()).len()
    }
    if i>0 and i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if has(slot("appendix")){heading(numbering:none)[附录];slot("appendix")}
  // The journal specifically requires references and annotations as footnotes,
  // not a generated bibliography section. User-entered material is kept intact.
  if has(slot("bib_manual")){block(width:100%,above:7.8pt,slot("bib_manual"))}
  if authors.len()>0{
    for a in authors{
      let units=a.affiliation_list.map(u=>u.name).filter(has)
      row([\[作者：#a.name#if units.len()>0{[，#units.join("；")]}\]])
    }
    if has(get("author_bio")){row([作者简介：#get("author_bio")])}
    if has(get("contact")){row([联系方式：#get("contact")])}
    for a in authors{
      if has(a.at("email",default:"")){row([#a.name：#a.email])}
    }
  }
}
