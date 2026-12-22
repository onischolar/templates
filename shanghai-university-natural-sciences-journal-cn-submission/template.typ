#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, breakable: false, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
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
 let field(k,x,face:song,z:12pt)=if has(x){
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  par(tx([#if has(k){strong(k);h(.35em)}#x],face:face,z:z))
 }
 let title(x,z:18pt,face:zh-sans,align-to:center)=if has(x) {
  block(width:100%,below:9pt,sticky:true,align(align-to,tx(x,z:z,face:face,bold:true)))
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
  if lines.len()>0 {block(width:100%,below:6pt,sticky:true,align(center,tx(lines.join(if en {", "}else{"，"}),z:if en {10.5pt}else{14pt},face:if en {latin-serif}else{zh-kai})))}
  let rr=keys.filter(u=>u in live and (not en or has(eng(u)))).map(k=>[#if show-id {(no(k)+". ")}#if en {eng(k)}else{k}])
  if rr.len()>0 {block(width:100%,below:6pt,sticky:true,align(center,tx([#if en {"("}else{"（"}#rr.join(if en {"; "}else{"；"})#if en {")"}else{"）"}],z:9pt,face:if en {latin-serif}else{zh-kai})))}
 }
 let heads=counter("shanghai-university-natural-head")
 set document(title:meta.title,author:authors.map(u=>u.name))
 set page(paper:"a4",margin:(x:20mm,y:25.4mm),header:none,footer:context {align(right,tx(numbering("- 1 -",counter(page).get().first()),z:9pt,face:latin-serif))},numbering:none)
 set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
 set footnote(numbering:"①")
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show heading:hd=>{
  let d=calc.min(hd.level,4)
  heads.step(level:d)
  context {
   let n=heads.get()
   let v=n.slice(0,calc.min(d,n.len())).map(str).join(".")
   block(sticky:true,above:if d==1 {7.8pt}else{0pt},below:0pt,{
    set par(first-line-indent:0pt)
    tx([#if v!="" {v;h(.5em)}#hd.body],z:if d==1 {14pt}else{10.5pt},face:if d < 3 {zh-sans}else{song},bold:d < 3)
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
 show figure.caption:set text(font:latin-serif.slice(0,5)+zh-sans,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let private-note=(("基金项目：","funding"),("通信作者：","correspondence")).filter(((_,k))=>named and has(f(k)))
 block(above:23.4pt,below:23.4pt,sticky:true,align(center,tx([#meta.title#if private-note.len()>0 {footnote(numbering:_=>[],{for (k,v) in private-note {field(k,f(v),z:7.5pt)}})}],z:22pt,face:zh-sans,bold:true)))
 if private-note.len()>0 {counter(footnote).update(0)}
 byline()
 field("摘要：",s("abstract"),z:9pt)
 if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join("；"),z:9pt)}
 let cls=(( "中图分类号：","clc"),("文献标志码：","document_code")).filter(((_,k))=>has(f(k)))
 if cls.len()>0 {par(first-line-indent:0pt,tx(cls.map(((k,v))=>[#strong(k)#f(v)]).join(h(2em)),z:9pt))}
 if has(f("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
  v(10pt)
  title(f("title_en"),z:14pt,face:latin-serif)
  byline(en:true)
  field("Abstract:",s("abstract-en"),face:latin-serif,z:10.5pt)
  if meta.keywords_en_list.len()>0 {field("Key words:",meta.keywords_en_list.join("; "),face:latin-serif,z:10.5pt)}
 }
 v(9pt)
 slots.body
 if has(s("appendix")) {s("appendix")}
 if named and has(s("acknowledgements")) {field("致谢：",s("acknowledgements"),z:9pt)}
 if slots-bib.len()>0 {
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  block(breakable:false,above:8pt,{
   block(below:6pt,tx([参考文献：],z:10.5pt,face:zh-sans,bold:true))
   oni-bib-default(mode:"hanging",entries:slots-bib.slice(0,1),leading:5pt,entry-spacing:5pt,hanging-indent:20pt)
  })
  if slots-bib.len()>1 {oni-bib-default(mode:"hanging",entries:slots-bib.slice(1),leading:5pt,entry-spacing:5pt,hanging-indent:20pt)}
 }
}
