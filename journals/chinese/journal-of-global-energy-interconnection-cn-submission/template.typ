#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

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
 let flagged=au.filter(a=>a.at("corresponding",default:false)==true)
 let cor=if has(val("corresponding_author")) {au.find(a=>a.name==val("corresponding_author"))}else if flagged.len()==1 {flagged.first()}else{none}
 let tx(s,x,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let centerline(x,above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,align(center,x))
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let f=if english {latin-serif}else{zh-fangsong}
   let current=au.filter(a=>has(get(a,k)))
   let known=current.map(own).flatten().dedup()
   if current.len()>0 {
    let names=current.map(a=>{
     let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
     let signs=(if units.len()>1 and ids.len()>0 {ids.join(",")}else{""})+(if cor!=none and a==cor {"*"}else{""})
     [#get(a,k)#if signs!="" {super(size:.65em,typographic:false,signs)}]
    })
    centerline(tx(if english {10.5pt}else{14pt},names.join(if english {", "}else{"，"}),font:f),below:4pt)
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {centerline(tx(9pt,if english {[(#rows.join("; "))]}else{[（#rows.join("；")）]},font:if english {latin-serif}else{zh-kai}),below:if english {12pt}else{10.5pt})}
   }
 }
 let row(k,v,english:false,size:10.5pt,below:4.5pt)=if has(v) {
   set par(first-line-indent:0pt,leading:14pt - size,spacing:14pt - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#strong(k)#v],font:if english {latin-serif}else{zh-serif}))
 }
 show:oni-academic-defaults
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(x:20mm,top:25mm,bottom:24mm),columns:2,header:none,footer:none,numbering:none)
 set columns(gutter:7.5mm)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:3.15pt,spacing:3.15pt)
 let introductory(h)=h.body==[引言] or h.body==[引　言]
 let number(ns,zero)=if zero {(ns.first() - 1,)+ns.slice(1)}else{ns}
 set heading(numbering:"1.1")
 show ref:r=>context {
   if r.element!=none and r.element.func()==heading {
     let nums=counter(heading).at(r.element.location())
     let h=query(heading.where(level:1)).first()
     link(r.target,number(nums,introductory(h)).map(str).join("."))
   } else {r}
 }
 show heading:it=>context {
   let d=it.at("depth",default:1)
   set par(first-line-indent:0pt)
   let first=query(heading.where(level:1)).at(0,default:none)
   let shown=number(counter(heading).get(),first!=none and introductory(first)).map(str).join(".")
   block(sticky:true,above:if d==1 {12pt}else if d==2 {6pt}else{0pt},below:if d==1 {12pt}else if d==2 {6pt}else{0pt},tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none {shown;h(.5em)}#it.body],font:if d<=2 {zh-sans}else{zh-serif},weight:if d>=3 {"bold"}else{"regular"}))
 }
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-kai,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let isn(n)=n.numbering!=none and numbering(n.numbering,1)==[]
 show footnote.entry:n=>if isn(n.note) {n.note.body}else{n}
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"（1）")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(font:(..latin-serif,..zh-serif),size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
   table(columns:t.columns,align:t.at("align",default:auto),table.header(table.hline(stroke:1.5pt),..hd.children,table.hline(stroke:1pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
  }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 set figure.caption(separator:h(.5em))
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-strong,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let section(k)=block(sticky:true,above:9pt,below:4.5pt,tx(12pt,k,font:zh-sans))
 let front={
   set par(first-line-indent:0pt)
   centerline(tx(22pt,meta.title,font:zh-sans),above:12pt,below:12pt)
   byline()
   if has(val("title_en")) {centerline(tx(12pt,val("title_en"),font:latin-serif,weight:"bold"),above:8pt,below:6pt)}
   byline(english:true)
   row([Abstract: ],slots.at("abstract-en",default:none),english:true,size:9pt)
   if meta.keywords_en_list.len()>0 {row([Keywords: ],meta.keywords_en_list.join("; "),english:true,size:9pt)}
   row([#text(font:zh-sans)[摘　　要：]],slots.at("abstract",default:none),size:9pt)
   if meta.keywords_list.len()>0 {row([#text(font:zh-sans)[关键字：]],meta.keywords_list.join("；"),size:9pt)}
   row([中图分类号：],val("classification_code"),size:9pt)
 }
 let private-funding={
   if named {
    if has(val("funding")) or has(val("funding_en")) {
      block(height:0pt,above:0pt,below:0pt,footnote(numbering:_=>[],{
       set text(font:zh-kai,size:7.5pt)
       if has(val("funding")) {[#text(font:zh-sans)[基金项目：]#val("funding")]}
       if has(val("funding_en")) {par([Funding: #val("funding_en")])}
      }))
      counter(footnote).update(0)
    }
   }
 }
 let article={
 slots.body
 if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
 if (slots.bibliography not in (none,[])) {
   section[参考文献]
   set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
   render-bib(slots.at("bib_manual",default:none), leading: 4.5pt, entry-spacing: 4.5pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4.5pt,entry-spacing:4.5pt)}
 }
 if named and ("biography" in slots or has(val("author_biography")) or (cor!=none and has(get(cor,"email")))) {
   section[作者简介：]
   set text(font:zh-kai,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
   if "biography" in slots {
     show figure.where(kind:image):set figure(numbering:none,supplement:none)
     slots.biography
   }
   else if has(val("author_biography")) {val("author_biography")}
   if cor!=none and has(get(cor,"email")) {[通信作者：#cor.name，E-mail: #cor.email]}
 }
 if "appendix" in slots {section[附录];slots.appendix}
 }
 context {
   let full=block(width:170mm,inset:(top:7mm),below:8pt,front)
   if measure(full,width:170mm).height < 185mm {
     place(top+center,scope:"parent",float:true,full)
     private-funding
     article
   } else {
     {
       set page(columns:1,margin:(x:20mm,top:32mm,bottom:25mm))
       private-funding
       front
     }
     article
   }
 }
}
