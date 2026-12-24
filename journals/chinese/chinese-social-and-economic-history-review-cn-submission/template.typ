#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(has).dedup()
  let ids(a)=a.affiliation_list.map(u=>u.name).filter(u=>u in units)
    .map(u=>str(units.position(x=>x==u)+1)).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  if named and authors.len()>0{
    row([作者信息],fs:18pt,face:zh-strong,weight:"bold",where:center)
    row(meta.title,fs:14pt,where:center)
    for a in authors{
      row([姓名：#a.name])
      let au=a.affiliation_list.map(a=>a.name).filter(has)
      if au.len()>0{row([单位：#au.join("；")])}
      if has(a.at("email",default:none)){row([邮箱：#a.email])}
    }
    if has(get("author_bio")){row([作者简介：#get("author_bio")])}
    if has(get("contact")){row([联系方式：#get("contact")])}
    pagebreak()
  }
  row(meta.title,fs:22pt,face:zh-strong,weight:"bold",where:center)
  if has(get("subtitle")){row([——#get("subtitle")],fs:16pt,face:zh-strong,where:center)}
  if authors.len()>0{
    row(authors.map(a=>[#a.name#if units.len()>1 and ids(a).len()>0{super(ids(a).join(","))}]).join([　]),fs:14pt,face:zh-kai,where:center)
    if units.len()>0{
      row([（#units.enumerate().map(((i,u))=>if units.len()>1{[#(i+1). #u]}else{u}).join([；])）],fs:10.5pt,where:center)
    }
  }
  if has(get("title_en")){row(get("title_en"),fs:14pt,face:latin-serif,where:center)}
  if has(slot("abstract")){row([#text(font:zh-strong)[［内容提要］]#slot("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[［关键词］]#meta.keywords_list.join("；")],fs:11pt)}
  if has(get("classification")){row([［中图分类号］#get("classification")],fs:10.5pt)}
  if named and has(get("funding")){
    place(bottom,float:true,clearance:9pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      row([［基金项目］#get("funding")],fs:10pt)
    }))
  }
  let hnum(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n．]}
    else{[（#n）]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,leading:6pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:x=>if x.level==1{align(center,x)}else{align(left,block(inset:(left:2em),x))}
  set footnote(numbering:n=>{
    let notes=query(footnote)
    let current=notes.at(n - 1,default:none)
    let i=if current==none{n}else{
      notes.slice(0,n).filter(f=>f.location().page()==current.location().page()).len()
    }
    if i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set footnote.entry(clearance:10pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  let clean(b)={
    if b.func()==footnote{clean(b.body)}
    else if b.func()==link and b.dest in targets{clean(b.body)}
    else if b.func()==[].func(){b.children.map(clean).join()}
    else if b.func()==par{par(clean(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(clean(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  show link:l=>if l.dest in targets{l.body}else{l}
  set figure(gap:6pt,numbering:"1")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  notes(slot("body"))
  if has(slot("appendix")){heading(numbering:none)[附录];notes(slot("appendix"))}
  if named and has(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  // The journal cites original sources in page-local notes, not a duplicate end list.
  if has(slot("bib_manual")){heading(numbering:none)[补充文献];slot("bib_manual")}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt)}
}
