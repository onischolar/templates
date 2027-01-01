#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let author=if meta.is_blind{none}else{meta.authors.at(0,default:none)}
  let units=if author==none{()}else{author.affiliation_list.map(u=>u.name).filter(has)}
  let notes=()
  if author!=none{
    if has(get("funding")){notes.push([基金项目：#get("funding")])}
    if has(get("author_bio")){notes.push([作者简介：#get("author_bio")])}
    if has(get("contact")){notes.push([联系方式：#get("contact")])}
    if has(author.at("email",default:none)){notes.push([E-mail：#author.email])}
  }
  set document(title:meta.title,author:if meta.is_blind{()}else{meta.authors.map(a=>a.name)})
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote.entry(gap:3pt,clearance:9pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,fs:20pt,face:zh-strong,weight:"bold",where:center)
  if has(get("subtitle")){row([——#get("subtitle")],fs:16pt,where:center)}
  if author!=none{
    row([
      #author.name
      #if notes.len()>0{footnote(numbering:"*",notes.join(linebreak()))}
    ],fs:14pt,where:center)
    if units.len()>0{row([（#units.join("；")）],fs:11pt,where:center)}
    if meta.authors.len()>1{row([本刊仅收独署稿。另列作者（供核对，非投稿署名）：#meta.authors.slice(1).map(a=>a.name).join("、")],fs:10pt,where:center)}
  }
  set footnote(numbering:n=>{
    let i=n - if notes.len()>0{1}else{0}
    if i>0 and i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:11pt)}
  if has(slot("abstract")){row([#strong[摘　要：]#slot("abstract")],fs:11pt)}
  if has(get("classification")){row([中图分类号：#get("classification")],fs:10.5pt)}
  if has(get("title_en")){row(get("title_en"),face:latin-serif,weight:"bold",fs:14pt,where:center)}
  if author!=none{
    if has(author.at("name_en",default:"")){row(author.name_en,face:latin-serif,where:center)}
    let eus=author.affiliation_list.map(u=>u.at("name_en",default:"")).filter(has)
    if eus.len()>0{row([(#eus.join("; "))],face:latin-serif,fs:11pt,where:center)}
  }
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:11pt)}
  let hnum(..ns)={
    let a=ns.pos()
    let i=a.last()
    if a.len()==1{[#numbering("一",i)、]}else if a.len()==2{[（#numbering("一",i)）]}else if a.len()==3{[#i.]}else{[（#i）]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:h=>if h.level==1{align(center,h)}else{align(left,h)}

  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if has(slot("appendix")){heading(numbering:none)[附录];slot("appendix")}
  if has(slot("bib_manual")) or has(slot("bibliography")){
    heading(numbering:none)[参考文献]
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{slot("bib_manual")}
    else{render-bib(slot("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
}
