#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let has(x)=x!=none and x!="" and x!=[]
 let song=latin-serif+zh-serif
 let tx(x,z:10.5pt,font:song,strong:false)=text(font:font,size:z,weight:if strong {"bold"}else{"regular"},top-edge:z,bottom-edge:0pt,x)
 let line(x,z:10.5pt,to:start,font:song,strong:false)=block(width:100%,below:6pt,align(to,tx(x,z:z,font:font,strong:strong)))
 let note-name=authors.map(a=>a.name).join("，")
 let front=(("作者简介：","author_biography"),("基金项目：","funding")).filter(((_,k))=>named and has(f(k)))
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:5pt,spacing:5pt,justify:true)
 set footnote(numbering:n=>numbering("①",calc.max(1,n - (if front.len()>0 {1}else{0}))))
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let c=counter("cm-h")
 show heading:hd=>{
  let d=calc.max(1,calc.min(hd.level,4))
  c.step(level:d)
  context {
   let n=c.get()
   let p=if d==1 {numbering("一",n.at(0,default:1))+"、"}
   else if d==2 {"（"+numbering("一",n.at(1,default:1))+"）"}
   else if d==3 {str(n.at(2,default:1))}
   else {"（"+str(n.at(3,default:1))+"）"}
   block(sticky:true,above:if d==1 {8pt}else{5pt},below:5pt,{
    set par(first-line-indent:0pt)
    tx([#p#h(.5em)#hd.body],z:if d==1 {12pt}else{10.5pt},font:if d < 3 {zh-sans}else{song},strong:true)
   })
  }
 }
 show ref:r=>context {
  if r.element!=none and r.element.func()==heading {link(r.element.location(),r.element.body)}else{r}
 }
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:(paint:black,thickness:.45pt),inset:(x:4pt,y:3pt))
 show table:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 line([#meta.title#if front.len()>0 {
  footnote(numbering:"*",front.map(((k,v))=>[#strong(k)#f(v)]).join(parbreak()))
 }],z:18pt,to:center,font:zh-sans,strong:true)
 if has(f("title_en")) {line(f("title_en"),z:12pt,to:center,font:latin-serif,strong:true)}
 if authors.len()>0 {line(note-name,z:12pt,to:center)}
 {
  set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if has(s("abstract")) {par([*摘要：*#s("abstract")])}
  if meta.keywords_list.len()>0 {par([*关键词：*#meta.keywords_list.join("；")])}
 }
 v(7pt)
 slots.body
 if has(s("appendix")) {s("appendix")}
 if named and has(s("acknowledgements")) {par([*致谢：*#s("acknowledgements")])}
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
  set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
  block(sticky:true,above:8pt,below:5pt,tx([参考文献：],font:zh-sans,strong:true))
  {set par(first-line-indent:0pt,hanging-indent:18pt,leading:4pt,spacing:4pt);slots.at("bib_manual", default: none)}
  if slots.bib_entries.len()>0 {
   oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4pt,entry-spacing:4pt,hanging-indent:18pt)
  }
 }
 if named and has(f("city_postcode")) {v(6pt);line(f("city_postcode"),to:end)}
}
