#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let au=if named {meta.authors}else{()}
 let get(o,k)={let x=o.at(k,default:"");if x==none {""}else{x}}
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(get(u,"name")))
 let rec=au.map(aff).flatten()
 let units=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let no(u)=units.position(n=>n==u)+1
 let en(u)={let s=rec.find(r=>r.name==u and has(get(r,"name_en")));if s==none {""}else{s.name_en}}
 let lf=(..latin-serif,..zh-serif).dedup()
 let tx(s,x,font:lf,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let centerline(x,above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,align(center,x))
 let para(x,english:false,indent:0pt,before:0pt,after:0pt,le:6.6pt,face:lf)=if has(x){
  set par(first-line-indent:(amount:indent,all:true),leading:le,spacing:le)
  block(width:100%,above:before,below:after,breakable:true,tx(9pt,x,font:if english {latin-serif}else{face}))
 }
 let caplabel(x)=tx(9pt,x,font:zh-sans)
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let f=if english {latin-serif}else{zh-sans}
   let current=au.filter(a=>has(get(a,k)))
   let known=current.map(own).flatten().dedup()
   if current.len()>0 {
    let names=current.map(a=>{
     let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
     [#get(a,k)#if units.len()>1 and ids.len()>0 {super(size:.68em,typographic:false,ids.join(","))}]
    })
    centerline(tx(10.5pt,names.join(if english {", "}else{"，"}),font:f),below:7pt)
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      let sep=if english {"; "}else{"；"}
      block(width:100%,below:6pt,breakable:true,align(if english {center}else{left},
        tx(if english {9pt}else{10.5pt},if english {[(#rows.join(sep))]}else{[（#rows.join(sep)）]},font:if english {latin-serif}else{f})))
    }
   }
 }
 let lead=8.8pt
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:2cm,header:none,footer:none,numbering:none)
 set text(font:lf,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:lead,spacing:lead)
 set heading(numbering:(..ns)=>{
  let n=ns.pos()
  if n.len()==1 {[#numbering("一",n.last())、]} else if n.len()==2 {[（#numbering("一",n.last())）]} else if n.len()==3 {[#n.last().]} else {[（#n.last()）]}
 })
 show heading: h1=>{
  let l=h1.level
  let size=if l==1 {14pt}else if l==2 {12pt}else{10.5pt}
  block(width:100%,sticky:true,above:if l==1 {15.6pt}else{8.8pt},below:if l==1 {11.4pt}else{6pt},{
   set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
   align(if l==1 {center}else{left},tx(size,[#if l>1 {h(size*2)}#if h1.numbering!=none {context counter(heading).display(h1.numbering);if l>=3 {h(.3em)}}#h1.body],font:zh-sans))
  })
 }
 set math.equation(numbering:"(1)",number-align:right,supplement:[式])
 show ref: r=>context {
   let el=r.element
   if el!=none and el.func()==math.equation and el.numbering!=none {
    link(el.location(),[式#numbering(el.numbering,..counter(math.equation).at(el.location()))])
   }else{r}
 }
 set figure(placement:none,numbering:"1")
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:cap=>block(width:100%,sticky:cap.kind==table,align(center,{
  set par(first-line-indent:0pt,justify:false,leading:5.1pt,spacing:5.1pt)
  tx(7.5pt,[#if cap.numbering!=none {cap.supplement;context cap.counter.display(cap.numbering);h(1em)}#cap.body])
 }))
 set table(stroke:(x,y)=> (top:.5pt,bottom:.5pt,left:if x>0 {.5pt}else{none},right:none))
 show table.cell: set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 let bion=if has(val("author_biography")) {val("author_biography")}else{slots.at("biography",default:none)}
 show footnote.entry:set text(font:lf,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let metadata-note=if named and (has(val("funding")) or has(bion)) {
  footnote(numbering:_=>[],[
   #if has(val("funding")) {[#caplabel([基金项目：])#val("funding")]}
   #if has(val("funding")) and has(bion) {linebreak()}
   #if has(bion) {[#caplabel([作者简介：])#bion]}
  ])
 }
 centerline(tx(22pt,[#meta.title#metadata-note],font:zh-sans),below:10.5pt)
 byline()
 let abz=slots.at("abstract",default:none)
 if has(abz) {para([#caplabel([摘要：])#abz],before:7pt,after:7pt,face:zh-kai)}
 if meta.keywords_list.len()>0 {para([#caplabel([关键词：])#meta.keywords_list.join("；")],after:4.8pt,face:zh-kai)}
 if has(val("classification")) or has(val("document_code")) {
  para([#if has(val("classification")) {[#caplabel([中图分类号：])#val("classification")]}#if has(val("document_code")) {if has(val("classification")) {h(2em)};[#caplabel([文献标识码：])#val("document_code")]}],after:7.5pt)
 }
 slots.body
 if named and has(slots.at("acknowledgements",default:none)){slots.acknowledgements}
 if slots.at("bibliography",default:none) not in (none,[]) {
  centerline(tx(10.5pt,[参考文献],font:zh-sans),above:11pt,below:6pt)
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  { {set par(first-line-indent:0pt,leading:4pt,spacing:4pt);(slots.at("bib_manual", default: none))};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4pt,entry-spacing:4pt)}}
 }
 if has(slots.at("appendix",default:none)){slots.appendix}
 if has(val("title_en")) {centerline(tx(12pt,val("title_en"),font:latin-serif,weight:"bold"),above:13pt,below:7.5pt)}
 if not has(val("title_en")) and au.any(a=>has(get(a,"name_en"))) {v(13pt)}
 byline(english:true)
 let abe=slots.at("abstract-en",default:none)
 if has(abe) {para([#tx(9pt,[Abstract: ],font:latin-serif,weight:"bold")#abe],english:true,after:3pt,le:1.4pt)}
 if meta.keywords_en_list.len()>0 {
  para([#tx(9pt,[Keywords: ],font:latin-serif,weight:"bold")#meta.keywords_en_list.join("; ")],english:true,le:1.4pt)
 }
}
