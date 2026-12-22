#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let f(k)=get(meta,k)
 let s(k)=get(slots,k)
 let has(x)=x!=none and x!="" and x!=[]
 let slots-bib=slots.bib_entries
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(get(u,"name")))
 let rec=authors.map(aff).flatten()
 let keys=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let no(k)=str(keys.position(x=>x==k)+1)
 let eng(k)={let a=rec.find(u=>u.name==k and has(get(u,"name_en")));if a!=none {a.name_en}}
 let song=latin-serif+zh-serif
 let tx(x,z:12pt,face:song,bold:false)=text(font:face,size:z,weight:if bold {"bold"}else{"regular"},top-edge:z,bottom-edge:0pt,x)
 let field(k,x,face:song,z:9pt)=if has(x){
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  par(tx([#if has(k){tx(k,z:z,face:if face==song {zh-sans}else{face});h(.35em)}#x],face:face,z:z))
 }
 let title(x,z:18pt,face:zh-sans,align-to:center)=if has(x) {
  block(width:100%,below:9pt,sticky:true,align(align-to,tx(x,z:z,face:face)))
 }
 let byline(en:false)={
  let k=if en {"name_en"}else{"name"}
  let a=authors.filter(a=>has(get(a,k)))
  let live=a.map(own).flatten().dedup()
  let show-id=keys.len()>1
  let lines=a.map(a=>{
   let n=own(a).filter(u=>not en or has(eng(u))).map(no)
   [#get(a,k)#if show-id and n.len()>0 {super(size:.65em,typographic:false,n.join(","))}]
  })
  if lines.len()>0 {block(width:100%,below:6pt,sticky:true,align(center,tx(lines.join(if en {", "}else{"，"}),z:9pt,face:if en {latin-serif}else{song})))}
  let rr=keys.filter(u=>u in live and (not en or has(eng(u)))).map(k=>[#if show-id {(no(k)+". ")}#if en {eng(k)}else{k}])
  if rr.len()>0 {block(width:100%,below:6pt,sticky:true,align(center,tx([#if en {"("}else{"（"}#rr.join(if en {"; "}else{"；"})#if en {")"}else{"）"}],z:9pt,face:if en {latin-serif}else{song})))}
 }
 let heads=counter("ucas-management-review-head")
 set document(title:meta.title,author:authors.map(u=>u.name))
 set page(paper:"a4",margin:(x:25mm,y:25mm),header:none,footer:none)
 set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",weight:"regular")
 set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
 set footnote(numbering:"①")
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show heading:hd=>{
  let d=calc.min(hd.level,4)
  heads.step(level:d)
  context {
   let n=heads.get()
   let v=if d==1 {""}else if d==2 {str(n.at(1,default:1))+"、"}else if d==3 {"（"+str(n.at(2,default:1))+"）"}else{numbering("A.",n.at(3,default:1))}
   block(width:100%,sticky:true,above:if d==1 {10pt}else{6pt},below:if d==1 {7pt}else{0pt},align(if d==1 {center}else{left},{
    set par(first-line-indent:0pt)
    tx([#v#hd.body],z:if d==1 {16pt}else{10.5pt},face:if d==1 {zh-sans}else if d==2 {zh-kai}else{song})
   }))
  }
 }
 show ref:r=>context {
  if r.element!=none and r.element.func()==heading {link(r.element.location(),r.element.body)}else{r}
 }
 show strong:e=>e.body
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(align:center,stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  if t.children.any(x=>x.func() in (table.hline,table.vline)){t}
  else {
   let hd=t.children.at(0,default:none)
   if hd!=none and hd.func()==table.header {
    table(columns:t.columns,table.header(table.hline(stroke:.85pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.85pt))
   }else{table(columns:t.columns,table.hline(y:0,stroke:.85pt),table.hline(y:1,stroke:.45pt),..t.children,table.hline(stroke:.85pt))}
  }
 }
 show figure.where(kind:image):set figure(supplement:[图],placement:auto)
 show figure.where(kind:table):set figure(supplement:[表],placement:auto)
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:latin-serif.slice(0,5)+zh-sans,size:9pt,weight:"regular",top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let private-note=(("基金项目：","funding"),("作者简介：","author_biography")).filter(((_,k))=>named and has(f(k)))
 block(width:100%,above:8pt,below:13pt,sticky:true,align(center,tx([#meta.title#if private-note.len()>0 {footnote(numbering:_=>[],{for (k,v) in private-note {field(k,f(v),z:9pt)}})}],z:22pt,face:song)))
 if private-note.len()>0 {counter(footnote).update(0)}
 byline()
 field("摘要：",s("abstract"),z:9pt)
 if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join("；"),z:9pt)}
 v(9pt)
 slots.body
 if has(s("appendix")) {s("appendix")}
 if named and has(s("acknowledgements")) {field("致谢：",s("acknowledgements"),z:9pt)}
 if slots-bib.len()>0 {
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  block(breakable:false,above:8pt,{
   block(below:6pt,tx([参考文献：],z:9pt,face:zh-sans))
   oni-bib-default(mode:"hanging",entries:slots-bib.slice(0,1),leading:5pt,entry-spacing:5pt,hanging-indent:20pt)
  })
  if slots-bib.len()>1 {oni-bib-default(mode:"hanging",entries:slots-bib.slice(1),leading:5pt,entry-spacing:5pt,hanging-indent:20pt)}
 }
 if has(f("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
  v(10pt)
  title(f("title_en"),z:14pt,face:latin-serif)
  byline(en:true)
  field("Abstract:",s("abstract-en"),face:latin-serif,z:9pt)
  if meta.keywords_en_list.len()>0 {field("Key words:",meta.keywords_en_list.join("; "),face:latin-serif,z:9pt)}
 }
}
