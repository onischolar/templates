#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let pitch=18pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  if authors.len()>0{
    row([作者信息],fs:18pt,face:zh-strong,weight:"bold",where:center)
    row(meta.title,fs:14pt,where:center)
    if has(get("title_en")){row(get("title_en"),face:latin-serif,where:center)}
    for a in authors{
      row([姓名：#a.name #if has(a.at("name_en",default:"")){a.name_en}])
      let au=a.affiliation_list.map(u=>u.name).filter(has)
      if au.len()>0{row([单位：#au.join("；")])}
      if has(a.at("email",default:none)){row([邮箱：#a.email])}
    }
    if has(get("contact")){row([联系方式：#get("contact")])}
    if has(get("author_bio")){row([作者简介：#get("author_bio")])}
    if has(get("funding")){row([基金项目：#get("funding")])}
    pagebreak()
  }
  row(meta.title,fs:20pt,face:zh-strong,weight:"bold",where:center)
  if has(get("subtitle")){row([——#get("subtitle")],fs:16pt,where:center)}
  if has(slot("abstract")){row([#text(font:zh-strong,weight:"bold")[［摘　要］]#slot("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[［关键词］]#meta.keywords_list.join("；")],fs:11pt)}
  if has(get("classification")){row([［中图分类号］#get("classification")],fs:10.5pt)}
  if has(get("title_en")){row(get("title_en"),fs:14pt,face:latin-serif,weight:"bold",where:center)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt)}
  let hnum(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n.]}
    else{[（#n）]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:h=>if h.level==1{align(center,h)}else{align(left,block(inset:(left:2em),h))}
  set footnote(numbering:n=>{
    let notes=query(footnote)
    let current=notes.at(n - 1,default:none)
    let i=if current==none{n}else{
      notes.slice(0,n).filter(f=>f.location().page()==current.location().page()).len()
    }
    if i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set footnote.entry(clearance:10pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show cite:it=>super(it)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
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
